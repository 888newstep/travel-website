package travel.route.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import travel.common.entity.route_planning.Route;
import travel.common.entity.travel_recommendation.City;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;
import travel.route.dto.route.RouteTransferAdvice;
import travel.route.service.impl.RouteTransferServiceImpl;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

/**
 * 跨城接驳：能不能算出里程、算不出来时是否诚实降级、以及是否只给 12306 深链而不编造车次。
 */
class RouteTransferServiceImplTest {

    private RouteService routeService;
    private CityMapper cityMapper;
    private AMapService aMapService;
    private RouteTransferServiceImpl service;

    @BeforeEach
    void setUp() {
        routeService = mock(RouteService.class);
        cityMapper = mock(CityMapper.class);
        aMapService = mock(AMapService.class);
        service = new RouteTransferServiceImpl(routeService, cityMapper, aMapService);
    }

    private City city(int id, String name, String lng, String lat) {
        City city = new City();
        city.setId(id);
        city.setName(name);
        city.setLongitude(lng == null ? null : new BigDecimal(lng));
        city.setLatitude(lat == null ? null : new BigDecimal(lat));
        return city;
    }

    private Route route(int id, int cityId) {
        Route route = new Route();
        route.setId(id);
        route.setTitle("北京经典3日游");
        route.setCityId(cityId);
        return route;
    }

    private Map<String, Object> amap(Object distance, Object duration) {
        Map<String, Object> map = new HashMap<>();
        map.put("dataAvailable", true);
        map.put("distance", distance);
        map.put("duration", duration);
        return map;
    }

    @Test
    void sameCityRouteNeedsNoTransfer() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));

        RouteTransferAdvice advice = service.buildAdvice(1, 2);

        assertFalse(advice.crossCity());
        assertNull(advice.driveKm());
        assertTrue(advice.notes().contains("同城路线，无需跨城接驳"));
    }

    @Test
    void crossCityReturnsDriveAndTransitMetrics() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(1)).thenReturn(city(1, "南京", "118.796877", "32.060255"));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));
        when(aMapService.drivingRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble()))
                .thenReturn(amap(1_032_400, 41_400));
        Map<String, Object> transit = new HashMap<>();
        transit.put("distance", "1032000");
        transit.put("duration", 16200);
        transit.put("cost", "443.5");
        when(aMapService.transitRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble(), anyString()))
                .thenReturn(transit);

        RouteTransferAdvice advice = service.buildAdvice(1, 1);

        assertTrue(advice.crossCity());
        assertEquals("南京", advice.fromCity());
        assertEquals("北京", advice.toCity());
        assertEquals(1032, advice.driveKm());
        assertEquals(690, advice.driveMinutes());
        assertEquals(270, advice.transitMinutes());
        assertEquals(443.5, advice.transitCost());
        assertTrue(advice.railQueryUrl().startsWith("https://kyfw.12306.cn/otn/leftTicket/init?"));
        // 车次/余票不内置，只能给官方查询入口
        assertTrue(advice.railQueryUrl().contains("fs="));
        assertTrue(advice.railQueryUrl().contains("ts="));
        assertTrue(advice.notes().stream().anyMatch(note -> note.contains("12306")));
    }

    @Test
    void amapFailureDegradesWithNotesInsteadOfFakeNumbers() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(1)).thenReturn(city(1, "南京", "118.796877", "32.060255"));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));
        when(aMapService.drivingRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble())).thenReturn(null);
        when(aMapService.transitRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble(), anyString())).thenReturn(null);

        RouteTransferAdvice advice = service.buildAdvice(1, 1);

        assertNull(advice.driveKm());
        assertNull(advice.driveMinutes());
        assertNull(advice.transitMinutes());
        assertNull(advice.transitCost());
        assertTrue(advice.notes().stream().anyMatch(note -> note.contains("驾车路径不可用")));
        assertTrue(advice.notes().stream().anyMatch(note -> note.contains("公共交通")));
    }

    @Test
    void missingCoordinateSkipsDistanceComputation() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(1)).thenReturn(city(1, "南京", null, null));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));

        RouteTransferAdvice advice = service.buildAdvice(1, 1);

        assertTrue(advice.crossCity());
        assertNull(advice.driveKm());
        assertTrue(advice.notes().stream().anyMatch(note -> note.contains("缺少城市中心坐标")));
    }

    @Test
    void unparsableTransitCostBecomesNull() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(1)).thenReturn(city(1, "南京", "118.796877", "32.060255"));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));
        when(aMapService.drivingRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble())).thenReturn(amap(900_000, 36_000));
        Map<String, Object> transit = new HashMap<>();
        transit.put("duration", 15000);
        transit.put("cost", "[]");
        when(aMapService.transitRoute(anyDouble(), anyDouble(), anyDouble(), anyDouble(), anyString()))
                .thenReturn(transit);

        RouteTransferAdvice advice = service.buildAdvice(1, 1);

        assertNull(advice.transitCost());
        assertEquals(250, advice.transitMinutes());
    }

    @Test
    void noOriginCityFallsBackToSameCityConclusion() {
        when(routeService.getById(1)).thenReturn(route(1, 2));
        when(cityMapper.selectById(2)).thenReturn(city(2, "北京", "116.407526", "39.904030"));

        RouteTransferAdvice advice = service.buildAdvice(1, null);

        assertFalse(advice.crossCity());
        assertEquals("北京", advice.toCity());
    }
}
