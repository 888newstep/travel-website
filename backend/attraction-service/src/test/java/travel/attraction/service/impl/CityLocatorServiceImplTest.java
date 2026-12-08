package travel.attraction.service.impl;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import travel.attraction.dto.NearestCityResponse;
import travel.common.entity.travel_recommendation.City;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class CityLocatorServiceImplTest {

    private CityMapper cityMapper;
    private AMapService aMapService;
    private CityLocatorServiceImpl service;

    private City city(int id, String name, double lat, double lng) {
        City city = new City();
        city.setId(id);
        city.setName(name);
        city.setLatitude(BigDecimal.valueOf(lat));
        city.setLongitude(BigDecimal.valueOf(lng));
        return city;
    }

    @BeforeEach
    void setUp() {
        cityMapper = mock(CityMapper.class);
        aMapService = mock(AMapService.class);
        service = new CityLocatorServiceImpl(cityMapper, aMapService, new ObjectMapper());
        when(cityMapper.selectList(null)).thenReturn(List.of(
                city(1, "北京", 39.904, 116.407),
                city(10, "南京", 32.060, 118.796),
                city(2, "上海", 31.230, 121.474)));
    }

    @Test
    void 逆地理命中时返回对应城市() {
        when(aMapService.reverseGeocode(118.796, 32.060)).thenReturn(Map.of(
                "formattedAddress", "江苏省南京市玄武区",
                "addressComponent", Map.of("province", "江苏省", "city", "南京市", "adcode", "320102")));

        NearestCityResponse response = service.locate(118.796, 32.060);

        assertEquals(10, response.cityId());
        assertEquals("南京", response.name());
        assertEquals("AMAP", response.source());
        assertEquals("江苏省南京市玄武区", response.formattedAddress());
    }

    @Test
    void 直辖市city字段为空时退回province() {
        when(aMapService.reverseGeocode(116.407, 39.904)).thenReturn(Map.of(
                "formattedAddress", "北京市东城区",
                "addressComponent", Map.of("province", "北京市", "city", "")));

        NearestCityResponse response = service.locate(116.407, 39.904);

        assertEquals(1, response.cityId());
        assertEquals("AMAP", response.source());
    }

    @Test
    void 逆地理不可用时退化为最近城市中心() {
        when(aMapService.reverseGeocode(anyDouble(), anyDouble())).thenReturn(null);

        NearestCityResponse response = service.locate(118.90, 32.10);

        assertEquals(10, response.cityId());
        assertEquals("NEAREST_CITY", response.source());
        assertTrue(response.distanceKm() != null && response.distanceKm() < 30);
    }

    @Test
    void 逆地理抛异常时不影响兜底() {
        when(aMapService.reverseGeocode(anyDouble(), anyDouble())).thenThrow(new RuntimeException("quota"));

        NearestCityResponse response = service.locate(121.5, 31.2);

        assertEquals(2, response.cityId());
        assertEquals("NEAREST_CITY", response.source());
    }

    @Test
    void 非法坐标拒绝() {
        assertThrows(BusinessException.class, () -> service.locate(999, 32));
        assertThrows(BusinessException.class, () -> service.locate(118, -91));
    }

    @Test
    void 城市名比对兼容市字后缀() {
        assertTrue(CityLocatorServiceImpl.sameCity("南京", "南京市"));
        assertTrue(CityLocatorServiceImpl.sameCity("北京", "北京市"));
        assertTrue(CityLocatorServiceImpl.sameCity("南京", "南京"));
        assertTrue(!CityLocatorServiceImpl.sameCity("南京", "上海市"));
    }
}
