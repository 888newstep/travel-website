package travel.route.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import travel.common.entity.route_planning.Route;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.security.AuthenticatedUserSupport;
import travel.common.utils.Result;
import travel.route.dto.route.RoutePlanResponse;
import travel.route.service.RoutePlanService;
import travel.route.service.RouteService;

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

    @GetMapping("/{id}/plan")
    public Result<RoutePlanResponse> getRoutePlan(@PathVariable Integer id) {
        requireReadableRoute(id);
        return Result.success("获取行程计划成功", routePlanService.buildPlan(id));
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
