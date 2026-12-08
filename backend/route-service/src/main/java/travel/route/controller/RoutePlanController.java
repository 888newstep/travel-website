package travel.route.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import travel.common.entity.route_planning.Route;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.security.AuthenticatedUserSupport;
import travel.common.utils.Result;
import travel.route.dto.route.RoutePlanResponse;
import travel.route.dto.route.RouteTransferAdvice;
import travel.route.service.RoutePlanService;
import travel.route.service.RouteService;
import travel.route.service.RouteTransferService;

import java.util.Objects;

/**
 * 路线行程计划：点进路线后看到"第几天几点到哪、多远、多少钱、什么天气"。
 */
@RestController
@RequestMapping("/routes")
@RequiredArgsConstructor
public class RoutePlanController {

    private final RouteService routeService;
    private final RoutePlanService routePlanService;
    private final RouteTransferService routeTransferService;

    @GetMapping("/{id}/plan")
    public Result<RoutePlanResponse> getRoutePlan(@PathVariable Integer id) {
        requireReadableRoute(id);
        return Result.success("获取行程计划成功", routePlanService.buildPlan(id));
    }

    /**
     * 跨城接驳建议：从用户所在城市到路线所在城市怎么去。
     *
     * <p>只返回能算出来的部分（自驾里程/耗时、公共交通时长/票价）和 12306 官方查询深链，
     * 不内置车次与余票 —— 那需要 12306 内部接口，既不合规也不稳定。
     */
    @GetMapping("/{id}/transfer")
    public Result<RouteTransferAdvice> getRouteTransfer(@PathVariable Integer id,
                                                        @RequestParam(value = "fromCityId", required = false) Integer fromCityId) {
        requireReadableRoute(id);
        return Result.success("获取跨城接驳建议成功", routeTransferService.buildAdvice(id, fromCityId));
    }

    /**
     * 与 {@link RouteTrafficController} 保持同一可见性口径：公开且已发布，或本人创建。
     */
    private void requireReadableRoute(Integer routeId) {
        if (routeId == null || routeId <= 0) {
            throw new BusinessException(ErrorCodeEnum.PARAM_ERROR);
        }
        Route route = routeService.getById(routeId);
        if (route == null) {
            throw new BusinessException(ErrorCodeEnum.ROUTE_NOT_EXIST);
        }
        Integer currentUserId = AuthenticatedUserSupport.getIntegerUserIdOrNull();
        boolean publishedPublic = "PUBLISHED".equals(route.getStatus()) && Boolean.TRUE.equals(route.getIsPublic());
        if (!publishedPublic && !Objects.equals(route.getUserId(), currentUserId)) {
            throw new BusinessException(ErrorCodeEnum.NO_PERMISSION);
        }
    }
}
