package travel.attraction.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import travel.attraction.dto.NearestCityResponse;
import travel.attraction.service.CityLocatorService;
import travel.common.entity.travel_recommendation.City;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;

import java.util.Comparator;
import java.util.List;
import java.util.Map;

/**
 * 就近城市解析实现。
 *
 * <p>三级降级，任何一级失败都不让首页空白：
 * <ol>
 *   <li>高德逆地理拿到 city/adcode → 与平台城市表按名称匹配</li>
 *   <li>逆地理不可用（配额用尽 / 网络抖动）→ 按坐标算最近的城市中心</li>
 *   <li>平台城市表为空 → 抛业务异常，由前端回落到默认城市</li>
 * </ol>
 *
 * <p>只返回城市，不落库精确坐标——定位属于用户隐私，用完即弃。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CityLocatorServiceImpl implements CityLocatorService {

    private static final double EARTH_RADIUS_KM = 6371.0;

    private final CityMapper cityMapper;
    private final AMapService aMapService;
    private final ObjectMapper objectMapper;

    @Override
    public NearestCityResponse locate(double longitude, double latitude) {
        if (longitude < -180 || longitude > 180 || latitude < -90 || latitude > 90) {
            throw new BusinessException(ErrorCodeEnum.PARAM_ERROR);
        }
        List<City> cities = cityMapper.selectList(null);
        if (cities.isEmpty()) {
            throw new BusinessException(ErrorCodeEnum.CITY_NOT_EXIST);
        }

        // 一级：逆地理
        String province = null;
        String formattedAddress = null;
        try {
            Map<String, Object> geo = aMapService.reverseGeocode(longitude, latitude);
            if (geo != null) {
                formattedAddress = asText(geo.get("formattedAddress"));
                province = cityFromComponent(geo.get("addressComponent"));
                if (province != null) {
                    for (City city : cities) {
                        if (sameCity(city.getName(), province)) {
                            return new NearestCityResponse(city.getId(), city.getName(), province,
                                    "AMAP", formattedAddress, null);
                        }
                    }
                }
            }
        } catch (RuntimeException exception) {
            log.warn("逆地理解析城市失败，退化为最近城市中心: {}", exception.getMessage());
        }

        // 二级：最近城市中心
        City nearest = cities.stream()
                .filter(city -> city.getLatitude() != null && city.getLongitude() != null)
                .min(Comparator.comparingDouble(city -> haversineKm(latitude, longitude,
                        city.getLatitude().doubleValue(), city.getLongitude().doubleValue())))
                .orElse(cities.get(0));
        double distance = nearest.getLatitude() == null ? 0.0
                : haversineKm(latitude, longitude,
                nearest.getLatitude().doubleValue(), nearest.getLongitude().doubleValue());
        log.info("按坐标就近匹配城市: city={}, distanceKm={}", nearest.getName(), Math.round(distance));
        return new NearestCityResponse(nearest.getId(), nearest.getName(), province,
                "NEAREST_CITY", formattedAddress, Math.round(distance * 10) / 10.0);
    }

    /** 高德 addressComponent 里"市"可能为空（直辖市的 city 数组为空，需要退回 province）。 */
    private String cityFromComponent(Object component) {
        if (component == null) {
            return null;
        }
        JsonNode node = objectMapper.valueToTree(component);
        String city = node.path("city").asText("");
        if (!city.isBlank()) {
            return city;
        }
        String provinceName = node.path("province").asText("");
        return provinceName.isBlank() ? null : provinceName;
    }

    /** 城市名比对：库里是"北京"，高德返回"北京市"。 */
    static boolean sameCity(String dbName, String amapName) {
        if (dbName == null || amapName == null) {
            return false;
        }
        String left = dbName.trim();
        String right = amapName.trim();
        if (left.equals(right)) {
            return true;
        }
        String normalizedRight = right.endsWith("市") ? right.substring(0, right.length() - 1) : right;
        return left.equals(normalizedRight) || right.startsWith(left) || left.startsWith(normalizedRight);
    }

    private static String asText(Object value) {
        return value == null ? null : value.toString();
    }

    static double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double h = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        return EARTH_RADIUS_KM * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
    }
}
