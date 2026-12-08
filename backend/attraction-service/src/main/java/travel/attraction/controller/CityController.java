package travel.attraction.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import travel.common.enums.ErrorCodeEnum;
import travel.common.entity.travel_recommendation.City;
import travel.common.exception.BusinessException;
import travel.common.mapper.travel_recommendation_mapper.CityMapper;
import travel.common.utils.Result;

import java.util.List;

@RestController
@RequestMapping("/cities")
@RequiredArgsConstructor
public class CityController {

    private final CityMapper cityMapper;

    private final travel.attraction.service.CityLocatorService cityLocatorService;

    /**
     * 获取所有城市列表
     * GET /api/cities
     */
    @GetMapping
    public Result<List<City>> getAllCities() {
        List<City> cities = cityMapper.selectList(null);
        return Result.success("查询城市列表成功", cities);
    }

    /**
     * 根据坐标解析就近城市：前端拿到浏览器定位后调用，用于把默认城市从硬编码的北京换成用户实际所在城市。
     * GET /api/cities/nearest?longitude=118.79&latitude=32.06
     */
    @GetMapping("/nearest")
    public Result<travel.attraction.dto.NearestCityResponse> getNearestCity(
            @RequestParam double longitude, @RequestParam double latitude) {
        return Result.success("解析就近城市成功", cityLocatorService.locate(longitude, latitude));
    }

    /**
     * 根据ID获取城市
     * GET /api/cities/{id}
     */
    @GetMapping("/{id}")
    public Result<City> getCityById(@PathVariable Integer id) {
        City city = cityMapper.selectById(id);
        if (city == null) {
            throw new BusinessException(ErrorCodeEnum.CITY_NOT_EXIST);
        }
        return Result.success("查询城市成功", city);
    }
}
