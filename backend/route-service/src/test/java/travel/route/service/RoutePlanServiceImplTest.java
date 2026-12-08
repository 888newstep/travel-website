package travel.route.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import travel.common.entity.route_planning.Route;
import travel.common.entity.route_planning.RouteAttraction;
import travel.common.entity.travel_recommendation.Attraction;
import travel.common.entity.travel_recommendation.City;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.AttractionMapper;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;
import travel.route.dto.route.RoutePlanResponse;
import travel.route.service.impl.RoutePlanServiceImpl;
import travel.route.service.support.RoadNetworkService;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class RoutePlanServiceImplTest {

    private RouteService routeService;
    private RouteAttractionService routeAttractionService;
    private AttractionMapper attractionMapper;
    private CityMapper cityMapper;
    private RoadNetworkService roadNetworkService;
    private AMapService aMapService;
    private RoutePlanServiceImpl service;

    @BeforeEach
    void setUp() {
        routeService = mock(RouteService.class);
        routeAttractionService = mock(RouteAttractionService.class);
        attractionMapper = mock(AttractionMapper.class);
        cityMapper = mock(CityMapper.class);
        roadNetworkService = mock(RoadNetworkService.class);
        aMapService = mock(AMapService.class);
        service = new RoutePlanServiceImpl(routeService, routeAttractionService, attractionMapper,
                cityMapper, roadNetworkService, aMapService);
    }

    private Route route(int id, int durationDays, Integer cityId) {
        Route route = new Route();
        route.setId(id);
        route.setTitle("南京民国2日游");
        route.setDurationDays(durationDays);
        route.setCityId(cityId);
        route.setDifficulty("中等");
        return route;
    }

    private Attraction attraction(int id, String name) {
        Attraction a = new Attraction();
        a.setId(id);
        a.setName(name);
        a.setTicketPrice(BigDecimal.ZERO);
        a.setOpeningHours("00:00-23:59");
        a.setLatitude(BigDecimal.valueOf(32.04));
        a.setLongitude(BigDecimal.valueOf(118.78));
        return a;
    }

    private RouteAttraction relation(int attractionId, int day, int order) {
        RouteAttraction relation = new RouteAttraction();
        relation.setRouteId(1);
        relation.setAttractionId(attractionId);
        relation.setDayNumber(day);
        relation.setVisitOrder(order);
        return relation;
    }

    private void stubCity() {
        City city = new City();
        city.setId(1);
        city.setName("南京");
        when(cityMapper.selectById(1)).thenReturn(city);
    }

    @Test
    void 路线不存在时抛业务异常() {
        when(routeService.getById(99)).thenReturn(null);
        assertThrows(BusinessException.class, () -> service.buildPlan(99));
    }

    @Test
    void 没有景点时给出诚实提示而不是报错() {
        when(routeService.getById(1)).thenReturn(route(1, 2, null));
        when(routeAttractionService.getByRouteIdOrderByDayAndVisit(1L)).thenReturn(List.of());

        RoutePlanResponse response = service.buildPlan(1);

        assertEquals(2, response.days().size(), "按 durationDays 补足空白天");
        assertTrue(response.notes().stream().anyMatch(note -> note.contains("还没有绑定景点")));
        assertEquals("NONE", response.distanceSource());
        assertEquals(0.0, response.totals().distanceKm());
    }

    @Test
    void 天气按天对齐且超出预报范围置空() {
        when(routeService.getById(1)).thenReturn(route(1, 3, 1));
        when(routeAttractionService.getByRouteIdOrderByDayAndVisit(1L))
                .thenReturn(List.of(relation(11, 1, 1), relation(12, 2, 1)));
        when(attractionMapper.selectBatchIds(List.of(11, 12)))
                .thenReturn(List.of(attraction(11, "总统府"), attraction(12, "中山陵")));
        stubCity();
        when(aMapService.getWeatherForecast("南京")).thenReturn(List.of(
                Map.of("date", "2026-12-08", "dayWeather", "晴", "nightWeather", "阴",
                        "dayTemp", 12, "nightTemp", 3, "dayWind", "东风"),
                Map.of("date", "2026-12-09", "dayWeather", "小雨", "nightWeather", "阴",
                        "dayTemp", 9, "nightTemp", 2, "dayWind", "北风")));
        when(roadNetworkService.roadDistanceKm(anyDouble(), anyDouble(), anyDouble(), anyDouble()))
                .thenReturn(-1.0);

        RoutePlanResponse response = service.buildPlan(1);

        assertEquals(3, response.days().size());
        assertEquals("晴", response.days().get(0).weather().dayWeather());
        assertEquals("小雨", response.days().get(1).weather().dayWeather());
        assertNull(response.days().get(2).weather(), "第三天超出预报范围");
        assertEquals(2, response.weather().size());
    }

    @Test
    void 路网不可用时退化为直线估算并说明来源() {
        when(routeService.getById(1)).thenReturn(route(1, 1, 1));
        when(routeAttractionService.getByRouteIdOrderByDayAndVisit(1L))
                .thenReturn(List.of(relation(11, 1, 1), relation(12, 1, 2)));
        Attraction far = attraction(12, "高淳老街");
        far.setLatitude(BigDecimal.valueOf(31.32));
        far.setLongitude(BigDecimal.valueOf(118.87));
        when(attractionMapper.selectBatchIds(List.of(11, 12)))
                .thenReturn(List.of(attraction(11, "总统府"), far));
        stubCity();
        when(aMapService.getWeatherForecast(anyString())).thenReturn(List.of());
        when(roadNetworkService.roadDistanceKm(anyDouble(), anyDouble(), anyDouble(), anyDouble()))
                .thenReturn(-1.0);

        RoutePlanResponse response = service.buildPlan(1);

        assertEquals("HAVERSINE", response.distanceSource());
        assertTrue(response.totals().distanceKm() > 0);
        assertTrue(response.notes().stream().anyMatch(note -> note.contains("直线估算")));
    }

    @Test
    void 路网可用时使用真实里程() {
        when(routeService.getById(1)).thenReturn(route(1, 1, 1));
        when(routeAttractionService.getByRouteIdOrderByDayAndVisit(1L))
                .thenReturn(List.of(relation(11, 1, 1), relation(12, 1, 2)));
        when(attractionMapper.selectBatchIds(List.of(11, 12)))
                .thenReturn(List.of(attraction(11, "总统府"), attraction(12, "中山陵")));
        stubCity();
        when(aMapService.getWeatherForecast(anyString())).thenReturn(List.of());
        when(roadNetworkService.roadDistanceKm(anyDouble(), anyDouble(), anyDouble(), anyDouble()))
                .thenReturn(7.5);

        RoutePlanResponse response = service.buildPlan(1);

        assertEquals("ROAD_NETWORK", response.distanceSource());
        assertEquals(7.5, response.totals().distanceKm());
        assertEquals(18, response.days().get(0).travelMinutes(), "7.5km / 25km/h = 18 分钟");
    }

    @Test
    void 部分路段在图外时报MIXED而非整体否定路网() {
        when(routeService.getById(1)).thenReturn(route(1, 1, 1));
        when(routeAttractionService.getByRouteIdOrderByDayAndVisit(1L))
                .thenReturn(List.of(relation(11, 1, 1), relation(12, 1, 2), relation(13, 1, 3)));
        when(attractionMapper.selectBatchIds(List.of(11, 12, 13)))
                .thenReturn(List.of(attraction(11, "总统府"), attraction(12, "中山陵"), attraction(13, "高淳老街")));
        stubCity();
        when(aMapService.getWeatherForecast(anyString())).thenReturn(List.of());
        // 第一段在图内（真实里程），第二段落在图外（返回 -1 触发降级）
        when(roadNetworkService.roadDistanceKm(anyDouble(), anyDouble(), anyDouble(), anyDouble()))
                .thenReturn(7.5, -1.0);

        RoutePlanResponse response = service.buildPlan(1);

        assertEquals("MIXED", response.distanceSource());
        assertTrue(response.notes().stream().anyMatch(note -> note.contains("超出图覆盖范围")));
    }
}
