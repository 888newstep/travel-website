package travel.route.service;

import travel.route.dto.route.RouteTransferAdvice;

/**
 * 跨城接驳建议：用户所在城市 → 路线所在城市。
 */
public interface RouteTransferService {

    /**
     * @param routeId    路线 ID（用它定位目的地城市）
     * @param fromCityId 用户所在城市；为空或与目的地同城时返回同城结论
     */
    RouteTransferAdvice buildAdvice(Integer routeId, Integer fromCityId);
}
