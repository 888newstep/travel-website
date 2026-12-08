package travel.route.service.impl;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import travel.common.entity.route_planning.Route;
import travel.common.entity.travel_recommendation.City;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.AMapService;
import travel.route.dto.route.RouteTransferAdvice;
import travel.route.service.RouteService;
import travel.route.service.RouteTransferService;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;

/**
 * 跨城接驳建议实现。
 *
 * <p>取数原则与项目其它地方一致：能算的才算，算不出来就说算不出来。
 * <ul>
 *   <li>自驾与公共交通都走高德路径规划，返回真实里程与耗时；</li>
 *   <li>铁路车次/余票没有公开接口，不内置、不编造，改为给出 12306 官方查询深链；</li>
 *   <li>任一来源失败只写进 notes，不阻断整体返回。</li>
 * </ul>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class RouteTransferServiceImpl implements RouteTransferService {

    /** 12306 官方余票查询页，参数为 query string 深链，不涉及任何抓取。 */
    private static final String RAIL_QUERY = "https://kyfw.12306.cn/otn/leftTicket/init";

    private final RouteService routeService;
    private final CityMapper cityMapper;
    private final AMapService aMapService;

    @Override
    public RouteTransferAdvice buildAdvice(Integer routeId, Integer fromCityId) {
        Route route = routeService.getById(routeId);
        if (route == null) {
            throw new BusinessException(ErrorCodeEnum.ROUTE_NOT_EXIST);
        }
        City destination = route.getCity() != null ? route.getCity() : cityMapper.selectById(route.getCityId());
        if (destination == null) {
            throw new BusinessException(ErrorCodeEnum.PARAM_ERROR);
        }
        City origin = fromCityId == null ? null : cityMapper.selectById(fromCityId);

        if (origin == null || Objects.equals(origin.getId(), destination.getId())) {
            return RouteTransferAdvice.sameCity(origin == null ? "未指定出发城市" : origin.getName(), destination.getName());
        }

        String fromName = origin.getName();
        String toName = destination.getName();
        List<String> notes = new ArrayList<>();

        if (!hasCoordinate(origin) || !hasCoordinate(destination)) {
            notes.add("出发地或目的地缺少城市中心坐标，无法计算接驳里程");
            return new RouteTransferAdvice(true, fromName, toName, null, null, null, null,
                    railQueryUrl(fromName, toName), notes);
        }

        double fromLng = origin.getLongitude().doubleValue();
        double fromLat = origin.getLatitude().doubleValue();
        double toLng = destination.getLongitude().doubleValue();
        double toLat = destination.getLatitude().doubleValue();

        Integer driveKm = null;
        Integer driveMinutes = null;
        Map<String, Object> driving = aMapService.drivingRoute(fromLng, fromLat, toLng, toLat);
        if (driving != null && Boolean.TRUE.equals(driving.get("dataAvailable"))) {
            Object distance = driving.get("distance");
            Object duration = driving.get("duration");
            if (distance instanceof Number number) {
                driveKm = (int) Math.round(number.doubleValue() / 1000.0);
            }
            if (duration instanceof Number number) {
                driveMinutes = (int) Math.round(number.doubleValue() / 60.0);
            }
        } else {
            notes.add("高德驾车路径不可用，自驾里程与耗时暂缺");
        }

        Integer transitMinutes = null;
        Double transitCost = null;
        Map<String, Object> transit = aMapService.transitRoute(fromLng, fromLat, toLng, toLat, fromName);
        if (transit != null) {
            Object duration = transit.get("duration");
            if (duration instanceof Number number) {
                transitMinutes = (int) Math.round(number.doubleValue() / 60.0);
            }
            transitCost = parseCost(transit.get("cost"));
        } else {
            notes.add("高德未返回跨城公共交通方案，请以 12306 或客运站当日班次为准");
        }

        notes.add("接驳时长为路径规划结果，不含候车、安检与中转换乘等待");
        notes.add("铁路车次与余票不在本系统留存范围，点击「查 12306 余票」按出发/到达城市跳到官方查询页");

        return new RouteTransferAdvice(true, fromName, toName, driveKm, driveMinutes,
                transitMinutes, transitCost, railQueryUrl(fromName, toName), notes);
    }

    private boolean hasCoordinate(City city) {
        BigDecimal lat = city.getLatitude();
        BigDecimal lng = city.getLongitude();
        return lat != null && lng != null && lat.abs().signum() > 0 && lng.abs().signum() > 0;
    }

    /** 高德公交方案里的 cost 是字符串（有时是"[]"），解析不出来就返回 null，不瞎填 0。 */
    private Double parseCost(Object raw) {
        if (raw == null) {
            return null;
        }
        String text = String.valueOf(raw).trim();
        if (text.isEmpty() || "[]".equals(text) || "null".equalsIgnoreCase(text)) {
            return null;
        }
        try {
            return Double.parseDouble(text);
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    /**
     * 12306 官方查询深链：默认查明天，城市名直接作为出发/到达站（12306 支持城市级模糊匹配）。
     */
    private String railQueryUrl(String fromCity, String toCity) {
        String date = LocalDate.now().plusDays(1).toString();
        return RAIL_QUERY
                + "?linktypeid=dc"
                + "&fs=" + encode(fromCity)
                + "&ts=" + encode(toCity)
                + "&date=" + date
                + "&flag=N,N,Y";
    }

    private String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}
