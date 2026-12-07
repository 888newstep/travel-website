package travel.route.algorithm;

import travel.common.entity.travel_recommendation.Attraction;
import travel.route.dto.route.RoutePlanResponse;

import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;

/**
 * 单日行程排布器（纯函数，不依赖 Spring/IO，便于单测）。
 *
 * <p>时间模型与 {@link travel.route.service.support.RouteScheduleValidator} 保持一致：
 * 09:00 出发、每站默认游览 90 分钟、站间驾车按 25km/h 城市均速折算。区别是这里要产出
 * 每一站的到达/离开时刻，所以不能只做"是否合规"的布尔判断，而是逐站推进时钟。
 *
 * <p>时间窗处理：
 * <ul>
 *   <li>早到早于开门时间 → 原地等待开门（物理上合法，只记一条提示）</li>
 *   <li>游览结束晚于闭馆 → 保持计划但记警告，不做删站（是否调整交给用户）</li>
 * </ul>
 */
public final class ItineraryPlanner {

    /** 每日出发时刻（分钟） */
    public static final int DAY_START_MINUTES = 9 * 60;
    /** 每站默认游览时长（分钟） */
    public static final int DEFAULT_VISIT_MINUTES = 90;
    /** 城市内驾车均速（km/h） */
    public static final double DRIVE_SPEED_KMH = 25.0;
    /** 每人每日餐饮预算（元） */
    public static final double MEAL_PER_DAY = 150.0;
    /** 市内交通单价（元/km） */
    public static final double TRANSPORT_PER_KM = 2.5;
    /** 市内交通单段最低消费（元），对应出租车起步价 */
    public static final double TRANSPORT_MIN_PER_LEG = 10.0;

    private ItineraryPlanner() {
    }

    /** 站间距离提供方：返回值带来源标记，便于前端区分"真实路网"与"直线估算"。 */
    public interface DistanceProvider {
        RoutePlanResponse.Leg between(Attraction from, Attraction to);
    }

    /**
     * 排布一天的行程。
     *
     * @param dayNumber  第几天（从 1 开始）
     * @param attractions 当天按游览顺序排好的景点
     * @param provider   站间距离来源
     * @return 当日计划（含时间轴、距离、预算、警告）
     */
    public static RoutePlanResponse.DayPlan planDay(int dayNumber,
                                                    List<Attraction> attractions,
                                                    DistanceProvider provider) {
        List<RoutePlanResponse.Visit> visits = new ArrayList<>();
        List<String> warnings = new ArrayList<>();

        double distanceKm = 0.0;
        int travelMinutes = 0;
        int visitMinutes = 0;
        double tickets = 0.0;
        double transport = 0.0;

        int clock = DAY_START_MINUTES;
        Attraction previous = null;

        for (int i = 0; i < attractions.size(); i++) {
            Attraction attraction = attractions.get(i);
            RoutePlanResponse.Leg leg = null;

            if (previous != null) {
                leg = provider.between(previous, attraction);
                int driveMinutes = driveMinutes(leg.distanceKm());
                distanceKm += leg.distanceKm();
                travelMinutes += driveMinutes;
                transport += Math.max(TRANSPORT_MIN_PER_LEG, leg.distanceKm() * TRANSPORT_PER_KM);
                clock += driveMinutes;
            }

            // 早到等待开门：不改变"到达即开始游览"的语义，只把时钟推到开门时刻
            int[] window = parseWindow(attraction.getOpeningHours());
            if (window != null) {
                if (clock < window[0]) {
                    warnings.add(attraction.getName() + " 于 " + formatClock(clock) + " 到达，早于开放时间 "
                            + formatClock(window[0]) + "，需等待开门");
                    clock = window[0];
                }
                int leave = clock + DEFAULT_VISIT_MINUTES;
                if (leave > window[1]) {
                    warnings.add(attraction.getName() + " 预计 " + formatClock(leave) + " 结束，晚于闭馆时间 "
                            + formatClock(window[1]) + "，建议缩短停留或调整顺序");
                }
            }

            int arriveAt = clock;
            int leaveAt = clock + DEFAULT_VISIT_MINUTES;
            clock = leaveAt;
            visitMinutes += DEFAULT_VISIT_MINUTES;

            double ticket = attraction.getTicketPrice() == null ? 0.0 : attraction.getTicketPrice().doubleValue();
            tickets += ticket;

            visits.add(new RoutePlanResponse.Visit(
                    i + 1,
                    attraction.getId(),
                    attraction.getName(),
                    attraction.getAddress(),
                    attraction.getOpeningHours(),
                    formatClock(arriveAt),
                    formatClock(leaveAt),
                    DEFAULT_VISIT_MINUTES,
                    round(ticket, 2),
                    attraction.getRating() == null ? null : attraction.getRating().doubleValue(),
                    leg));

            previous = attraction;
        }

        RoutePlanResponse.Budget dayBudget = new RoutePlanResponse.Budget(
                round(tickets, 2),
                attractions.isEmpty() ? 0.0 : MEAL_PER_DAY,
                round(transport, 2),
                round(tickets + (attractions.isEmpty() ? 0.0 : MEAL_PER_DAY) + transport, 2));

        return new RoutePlanResponse.DayPlan(
                dayNumber,
                null,
                round(distanceKm, 2),
                travelMinutes,
                visitMinutes,
                dayBudget,
                List.copyOf(visits),
                List.copyOf(warnings));
    }

    /** 驾车时长：按 25km/h 折算，最短 5 分钟（避免同点位出现 0 分钟段）。 */
    public static int driveMinutes(double km) {
        if (km <= 0) {
            return 0;
        }
        return Math.max(5, (int) Math.round(km / DRIVE_SPEED_KMH * 60));
    }

    /** openingHours 解析 "HH:mm-HH:mm"，无法解析（全天/休息中/空）返回 null = 不设窗。 */
    public static int[] parseWindow(String openingHours) {
        if (openingHours == null || openingHours.isBlank()) {
            return null;
        }
        String[] parts = openingHours.split("[-~—]");
        if (parts.length != 2) {
            return null;
        }
        try {
            int start = LocalTime.parse(parts[0].trim()).toSecondOfDay() / 60;
            int end = LocalTime.parse(parts[1].trim()).toSecondOfDay() / 60;
            if (end <= start) {
                return null;
            }
            return new int[]{start, end};
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    /**
     * 坐标直线距离（km，Haversine）。
     *
     * <p>只在真实路网不可用（GraphHopper 图未覆盖该城市/查询失败）时使用，
     * 用 1.25 的城市路网绕行系数做保守放大——宁可高估车程，也不要让用户按直线距离赶不上。
     */
    public static double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double latDelta = Math.toRadians(lat2 - lat1);
        double lonDelta = Math.toRadians(lon2 - lon1);
        double h = Math.sin(latDelta / 2) * Math.sin(latDelta / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDelta / 2) * Math.sin(lonDelta / 2);
        return 6371.0 * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
    }

    /** 城市路网绕行系数：直线距离放大到接近实际驾车里程。 */
    public static final double ROAD_DETOUR_FACTOR = 1.25;

    /** 分钟数格式化为 HH:mm。 */
    public static String formatClock(int minutes) {
        int normalized = ((minutes % (24 * 60)) + 24 * 60) % (24 * 60);
        return String.format("%02d:%02d", normalized / 60, normalized % 60);
    }

    static double round(double value, int scale) {
        double factor = Math.pow(10, scale);
        return Math.round(value * factor) / factor;
    }
}
