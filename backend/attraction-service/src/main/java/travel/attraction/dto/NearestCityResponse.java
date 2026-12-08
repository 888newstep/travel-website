package travel.attraction.dto;

/**
 * 就近城市解析结果。
 *
 * @param source      解析来源：AMAP（逆地理命中）/ NEAREST_CITY（逆地理不可用，按坐标取最近城市中心）/ DEFAULT（兜底）
 * @param formattedAddress 高德返回的结构化地址，便于前端展示"你在哪"
 * @param distanceKm  坐标到城市中心的直线距离，仅 NEAREST_CITY 时有意义
 */
public record NearestCityResponse(
        Integer cityId,
        String name,
        String province,
        String source,
        String formattedAddress,
        Double distanceKm) {
}
