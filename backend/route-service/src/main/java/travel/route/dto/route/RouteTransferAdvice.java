package travel.route.dto.route;

import java.util.List;

/**
 * 跨城接驳建议：从用户所在城市到路线所在城市怎么去。
 *
 * <p>为什么不做成"内置车次"：12306 没有公开 API，社区 MCP/爬虫依赖网页接口，
 * 既有合规风险又会在答辩现场随时失效。这里只提供两类<b>能算出来且可复现</b>的信息：
 * 高德驾车路径（里程/时长）和高德公共交通换乘（时长/参考票价），
 * 铁路车次与余票交给 12306 官方查询页，前端拼接深链，不编造车次。
 *
 * @param crossCity  起点城市与路线城市是否不同；false 时后面各项为 null
 * @param driveKm    自驾里程（公里，取整）
 * @param driveMinutes 自驾耗时（分钟，含高德实时路况）
 * @param transitMinutes 公共交通耗时（分钟，含换乘）
 * @param transitCost 公共交通参考票价（元，高德返回口径）
 * @param railQueryUrl 12306 官方余票查询深链（出发站/到达站/日期由城市名与次日拼出）
 * @param notes      降级与口径说明
 */
public record RouteTransferAdvice(
        boolean crossCity,
        String fromCity,
        String toCity,
        Integer driveKm,
        Integer driveMinutes,
        Integer transitMinutes,
        Double transitCost,
        String railQueryUrl,
        List<String> notes) {

    public static RouteTransferAdvice sameCity(String fromCity, String toCity) {
        return new RouteTransferAdvice(false, fromCity, toCity, null, null, null, null, null,
                List.of("同城路线，无需跨城接驳"));
    }
}
