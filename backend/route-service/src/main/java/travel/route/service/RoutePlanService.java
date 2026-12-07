package travel.route.service;

import travel.route.dto.route.RoutePlanResponse;

/**
 * 路线行程计划服务：把一条已保存的路线摊平成"第几天、几点到哪、多远、多少钱、什么天气"。
 */
public interface RoutePlanService {

    /**
     * 生成路线计划。
     *
     * @param routeId 路线 ID
     * @return 计划详情；路线不存在时抛业务异常
     */
    RoutePlanResponse buildPlan(Integer routeId);
}
