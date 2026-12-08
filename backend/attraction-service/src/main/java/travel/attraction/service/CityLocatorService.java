package travel.attraction.service;

import travel.attraction.dto.NearestCityResponse;

/**
 * 就近城市解析：把浏览器定位到的经纬度落成平台内的城市。
 */
public interface CityLocatorService {

    /**
     * 根据坐标解析城市。
     *
     * @param longitude 经度（GCJ-02，浏览器 geolocation 在国境内即为此坐标系）
     * @param latitude  纬度
     * @return 命中的城市 + 解析来源；完全无法解析时抛出业务异常
     */
    NearestCityResponse locate(double longitude, double latitude);
}
