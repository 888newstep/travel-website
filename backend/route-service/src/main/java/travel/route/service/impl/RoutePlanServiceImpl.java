package travel.route.service.impl;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import travel.common.entity.route_planning.Route;
import travel.common.entity.route_planning.RouteAttraction;
import travel.common.entity.travel_recommendation.Attraction;
import travel.common.entity.travel_recommendation.City;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.AttractionMapper;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;
import travel.route.algorithm.ItineraryPlanner;
import travel.route.dto.route.RoutePlanResponse;
import travel.route.service.RouteAttractionService;
import travel.route.service.RoutePlanService;
import travel.route.service.RouteService;
import travel.route.service.support.RoadNetworkService;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.TreeMap;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 路线计划实现：数据装配 + 距离/天气取数，排布计算交给 {@link ItineraryPlanner}。
 *
 * <p>取数策略：
 * <ul>
 *   <li>距离：优先 GraphHopper 真实路网（南京图），不可用时退化为 Haversine × 1.25，
 *       并在响应里用 distanceSource 和 notes 明确标注来源，不假装是真实里程。</li>
 *   <li>天气：高德 forecast（未来 4 天），按天序号对齐；超出范围的日期 weather 为 null 并给出提示。</li>
 * </ul>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class RoutePlanServiceImpl implements RoutePlanService {

    private static final String SOURCE_ROAD = "ROAD_NETWORK";
    private static final String SOURCE_ESTIMATE = "HAVERSINE";
    private static final String SOURCE_MIXED = "MIXED";

    private final RouteService routeService;
    private final RouteAttractionService routeAttractionService;
    private final AttractionMapper attractionMapper;
    private final CityMapper cityMapper;
    private final RoadNetworkService roadNetworkService;
    private final AMapService aMapService;

    @Override
    public RoutePlanResponse buildPlan(Integer routeId) {
        Route route = routeService.getById(routeId);
        if (route == null) {
            throw new BusinessException(ErrorCodeEnum.ROUTE_NOT_EXIST);
        }

        List<String> notes = new ArrayList<>();
        Map<Integer, List<Attraction>> attractionsByDay = loadAttractionsByDay(routeId, notes);

        int durationDays = route.getDurationDays() == null || route.getDurationDays() < 1
                ? Math.max(1, attractionsByDay.size())
                : route.getDurationDays();

        List<RoutePlanResponse.WeatherDay> forecasts = loadForecast(route.getCityId(), notes);
        boolean[] usedRoadNetwork = {false};
        boolean[] usedEstimate = {false};

        List<RoutePlanResponse.DayPlan> days = new ArrayList<>();
        for (int day = 1; day <= Math.max(durationDays, attractionsByDay.size()); day++) {
            List<Attraction> dayAttractions = attractionsByDay.getOrDefault(day, List.of());
            RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                    day, dayAttractions, (from, to) -> leg(from, to, usedRoadNetwork, usedEstimate));
            RoutePlanResponse.WeatherDay weather = day <= forecasts.size() ? forecasts.get(day - 1) : null;
            days.add(new RoutePlanResponse.DayPlan(
                    plan.dayNumber(),
                    weather,
                    plan.distanceKm(),
                    plan.travelMinutes(),
                    plan.visitMinutes(),
                    plan.budget(),
                    plan.visits(),
                    plan.warnings()));
        }

        // 三种来源分开报：全部走真实路网 / 部分落在图外 / 全部估算。
        // 以前只要有一段降级就整体标 HAVERSINE，会把已经算准的段也一起否定掉。
        String distanceSource;
        if (usedRoadNetwork[0] && usedEstimate[0]) {
            distanceSource = SOURCE_MIXED;
            notes.add("部分站间走真实路网，超出图覆盖范围的站点降级为坐标直线估算（× 1.25 绕行系数）");
        } else if (usedRoadNetwork[0]) {
            distanceSource = SOURCE_ROAD;
        } else if (usedEstimate[0]) {
            distanceSource = SOURCE_ESTIMATE;
            notes.add("站间距离均为坐标直线估算（路网图未覆盖该城市），已按 1.25 绕行系数放大");
        } else {
            distanceSource = "NONE";
        }

        return new RoutePlanResponse(
                route.getId(),
                route.getTitle(),
                cityName(route.getCityId()),
                durationDays,
                route.getDifficulty(),
                ItineraryPlanner.formatClock(ItineraryPlanner.DAY_START_MINUTES),
                distanceSource,
                sumBudget(days),
                sumTotals(days),
                forecasts,
                days,
                notes);
    }

    /** 按天分组装载景点；缺坐标的景点跳过并记一条说明。 */
    private Map<Integer, List<Attraction>> loadAttractionsByDay(Integer routeId, List<String> notes) {
        List<RouteAttraction> relations = routeAttractionService.getByRouteIdOrderByDayAndVisit(routeId.longValue());
        if (relations.isEmpty()) {
            notes.add("这条路线还没有绑定景点，暂无法生成行程安排");
            return Map.of();
        }

        List<Integer> attractionIds = relations.stream()
                .map(RouteAttraction::getAttractionId)
                .filter(Objects::nonNull)
                .distinct()
                .toList();
        Map<Integer, Attraction> attractionMap = attractionMapper.selectBatchIds(attractionIds).stream()
                .collect(Collectors.toMap(Attraction::getId, Function.identity()));

        // 保持关系表顺序：getByRouteIdOrderByDayAndVisit 已按 dayNumber, visitOrder 排序，直接追加即可
        Map<Integer, List<Attraction>> byDay = new TreeMap<>();
        for (RouteAttraction relation : relations) {
            Attraction attraction = attractionMap.get(relation.getAttractionId());
            if (attraction == null) {
                continue;
            }
            int day = relation.getDayNumber() == null || relation.getDayNumber() < 1 ? 1 : relation.getDayNumber();
            byDay.computeIfAbsent(day, key -> new ArrayList<>()).add(attraction);
        }

        long missingCoordinates = byDay.values().stream()
                .flatMap(List::stream)
                .filter(item -> item.getLatitude() == null || item.getLongitude() == null)
                .count();
        if (missingCoordinates > 0) {
            notes.add("有 " + missingCoordinates + " 个景点缺少坐标，站间距离按 0 计算");
        }
        return new LinkedHashMap<>(byDay);
    }

    /**
     * 站间交通段：真实路网优先，失败退化为直线估算。
     */
    private RoutePlanResponse.Leg leg(Attraction from, Attraction to,
                                      boolean[] usedRoadNetwork, boolean[] usedEstimate) {
        if (from.getLatitude() == null || from.getLongitude() == null
                || to.getLatitude() == null || to.getLongitude() == null) {
            return new RoutePlanResponse.Leg(0.0, 0, "NO_COORDINATE");
        }
        double lat1 = from.getLatitude().doubleValue();
        double lon1 = from.getLongitude().doubleValue();
        double lat2 = to.getLatitude().doubleValue();
        double lon2 = to.getLongitude().doubleValue();

        double km = roadNetworkService.roadDistanceKm(lat1, lon1, lat2, lon2);
        if (km >= 0) {
            usedRoadNetwork[0] = true;
            return new RoutePlanResponse.Leg(round(km), ItineraryPlanner.driveMinutes(km), SOURCE_ROAD);
        }
        usedEstimate[0] = true;
        double estimate = ItineraryPlanner.haversineKm(lat1, lon1, lat2, lon2)
                * ItineraryPlanner.ROAD_DETOUR_FACTOR;
        return new RoutePlanResponse.Leg(round(estimate), ItineraryPlanner.driveMinutes(estimate), SOURCE_ESTIMATE);
    }

    private List<RoutePlanResponse.WeatherDay> loadForecast(Integer cityId, List<String> notes) {
        if (cityId == null) {
            notes.add("路线未关联城市，无法获取天气预报");
            return List.of();
        }
        String city = cityName(cityId);
        if (city == null) {
            notes.add("未找到路线所属城市，无法获取天气预报");
            return List.of();
        }
        try {
            List<Map<String, Object>> raw = aMapService.getWeatherForecast(city);
            if (raw == null || raw.isEmpty()) {
                notes.add("天气预报暂不可用（高德接口无返回）");
                return List.of();
            }
            List<RoutePlanResponse.WeatherDay> result = new ArrayList<>();
            for (Map<String, Object> item : raw) {
                result.add(new RoutePlanResponse.WeatherDay(
                        text(item.get("date")),
                        text(item.get("week")),
                        text(item.get("dayWeather")),
                        text(item.get("nightWeather")),
                        integer(item.get("dayTemp")),
                        integer(item.get("nightTemp")),
                        text(item.get("dayWind"))));
            }
            return result;
        } catch (RuntimeException exception) {
            log.warn("获取天气预报失败: cityId={}, error={}", cityId, exception.getMessage());
            notes.add("天气预报获取失败，已省略该维度");
            return List.of();
        }
    }

    private String cityName(Integer cityId) {
        if (cityId == null) {
            return null;
        }
        City city = cityMapper.selectById(cityId);
        return city == null ? null : city.getName();
    }

    private RoutePlanResponse.Budget sumBudget(List<RoutePlanResponse.DayPlan> days) {
        double tickets = days.stream().mapToDouble(day -> day.budget().tickets()).sum();
        double meals = days.stream().mapToDouble(day -> day.budget().meals()).sum();
        double transport = days.stream().mapToDouble(day -> day.budget().transport()).sum();
        return new RoutePlanResponse.Budget(round(tickets), round(meals), round(transport),
                round(tickets + meals + transport));
    }

    private RoutePlanResponse.Totals sumTotals(List<RoutePlanResponse.DayPlan> days) {
        double distance = days.stream().mapToDouble(RoutePlanResponse.DayPlan::distanceKm).sum();
        int travel = days.stream().mapToInt(RoutePlanResponse.DayPlan::travelMinutes).sum();
        int visit = days.stream().mapToInt(RoutePlanResponse.DayPlan::visitMinutes).sum();
        int attractions = days.stream().mapToInt(day -> day.visits().size()).sum();
        return new RoutePlanResponse.Totals(round(distance), travel, visit, attractions);
    }

    private static double round(double value) {
        return Math.round(value * 100.0) / 100.0;
    }

    private static String text(Object value) {
        return value == null ? null : value.toString();
    }

    private static Integer integer(Object value) {
        return value instanceof Number number ? number.intValue() : null;
    }
}
