package travel.route.dto.route;

import java.util.List;

/**
 * 路线详情页的行程计划响应。
 *
 * <p>面向"点进去看具体安排"这一场景，把算法层的产出摊平成可展示的一天一天时间轴：
 * 每站到达/离开时间、站间距离与驾车耗时、门票与当日预算，外加聚合后的总距离/总耗时/总预算
 * 和按天对齐的城市天气预报。
 *
 * <p>四个维度都在这里显式建模，避免前端二次推算：
 * <ul>
 *   <li>时间：{@link Visit#arriveAt()} / {@link Visit#leaveAt()} / {@link DayPlan#visitMinutes()}</li>
 *   <li>距离：{@link DayPlan#distanceKm()} / {@link Leg#distanceKm()} + {@link Leg#source()}</li>
 *   <li>天气：{@link WeatherDay}</li>
 *   <li>预算：{@link Budget}</li>
 * </ul>
 *
 * @param distanceSource 距离来源说明：ROAD_NETWORK 表示真实路网，HAVERSINE 表示坐标直线估算降级
 * @param notes          诚实的降级说明（无天气预报、缺坐标、路网不可用等），前端直接展示
 */
public record RoutePlanResponse(
        Integer routeId,
        String title,
        String cityName,
        Integer durationDays,
        String difficulty,
        String startTime,
        String distanceSource,
        Budget budget,
        Totals totals,
        List<WeatherDay> weather,
        List<DayPlan> days,
        List<String> notes) {

    /** 预算分项，单位元，按单人计算。 */
    public record Budget(double tickets, double meals, double transport, double total) {
    }

    /** 全行程聚合指标。 */
    public record Totals(double distanceKm, int travelMinutes, int visitMinutes, int attractions) {
    }

    /** 单日天气预报（高德 casts 的一天）。 */
    public record WeatherDay(
            String date,
            String week,
            String dayWeather,
            String nightWeather,
            Integer dayTemp,
            Integer nightTemp,
            String wind) {
    }

    /** 一天的安排。 */
    public record DayPlan(
            int dayNumber,
            WeatherDay weather,
            double distanceKm,
            int travelMinutes,
            int visitMinutes,
            Budget budget,
            List<Visit> visits,
            List<String> warnings) {
    }

    /** 一个景点的到达离开时间与门票。 */
    public record Visit(
            int order,
            Integer attractionId,
            String name,
            String address,
            String openingHours,
            String arriveAt,
            String leaveAt,
            int stayMinutes,
            double ticketPrice,
            Double rating,
            Leg fromPrevious) {
    }

    /** 站间交通段。 */
    public record Leg(double distanceKm, int driveMinutes, String source) {
    }
}
