package travel.route.algorithm;

import org.junit.jupiter.api.Test;
import travel.common.entity.travel_recommendation.Attraction;
import travel.route.dto.route.RoutePlanResponse;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ItineraryPlannerTest {

    private Attraction attraction(String name, double ticket, String openingHours) {
        Attraction a = new Attraction();
        a.setId(name.hashCode());
        a.setName(name);
        a.setTicketPrice(BigDecimal.valueOf(ticket));
        a.setOpeningHours(openingHours);
        a.setLatitude(BigDecimal.valueOf(32.0));
        a.setLongitude(BigDecimal.valueOf(118.0));
        a.setRating(BigDecimal.valueOf(4.5));
        return a;
    }

    private final ItineraryPlanner.DistanceProvider fixedDistance =
            (from, to) -> new RoutePlanResponse.Leg(10.0, 24, "ROAD_NETWORK");

    @Test
    void 首站九点到达并停留九十分钟() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                1, List.of(attraction("夫子庙", 0, "00:00-23:59")), fixedDistance);

        RoutePlanResponse.Visit first = plan.visits().get(0);
        assertEquals("09:00", first.arriveAt());
        assertEquals("10:30", first.leaveAt());
        assertEquals(90, first.stayMinutes());
        assertNull(first.fromPrevious(), "首站没有前置交通段");
        assertEquals(0.0, plan.distanceKm());
    }

    @Test
    void 第二站到达时间等于前站离开加车程() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                1,
                List.of(attraction("夫子庙", 0, "00:00-23:59"), attraction("老门东", 0, "00:00-23:59")),
                fixedDistance);

        RoutePlanResponse.Visit second = plan.visits().get(1);
        assertEquals("10:54", second.arriveAt(), "10:30 离开 + 24 分钟车程");
        assertEquals(10.0, second.fromPrevious().distanceKm());
        assertEquals("ROAD_NETWORK", second.fromPrevious().source());
        assertEquals(10.0, plan.distanceKm());
        assertEquals(24, plan.travelMinutes());
        assertEquals(180, plan.visitMinutes());
    }

    @Test
    void 早到等待开门并记录提示() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                1, List.of(attraction("南京博物院", 0, "10:00-17:00")), fixedDistance);

        assertEquals("10:00", plan.visits().get(0).arriveAt(), "09:00 到达需等到 10:00 开门");
        assertEquals("11:30", plan.visits().get(0).leaveAt());
        assertTrue(plan.warnings().stream().anyMatch(w -> w.contains("早于开放时间")));
    }

    @Test
    void 闭馆前来不及会给出警告但不删站() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                1, List.of(attraction("朝天宫", 0, "09:00-09:30")), fixedDistance);

        assertEquals(1, plan.visits().size());
        assertTrue(plan.warnings().stream().anyMatch(w -> w.contains("晚于闭馆时间")));
    }

    @Test
    void 预算按门票餐饮交通三段计算() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(
                1,
                List.of(attraction("A", 60, null), attraction("B", 40, null)),
                fixedDistance);

        // 门票 100 + 餐饮 150 + 交通 max(10, 10km*2.5)=25
        assertEquals(100.0, plan.budget().tickets());
        assertEquals(150.0, plan.budget().meals());
        assertEquals(25.0, plan.budget().transport());
        assertEquals(275.0, plan.budget().total());
    }

    @Test
    void 空的一天不产生餐饮预算() {
        RoutePlanResponse.DayPlan plan = ItineraryPlanner.planDay(2, List.of(), fixedDistance);

        assertEquals(0, plan.visits().size());
        assertEquals(0.0, plan.budget().total());
        assertEquals(0, plan.visitMinutes());
    }

    @Test
    void 驾车时长按25公里每小时且有5分钟下限() {
        assertEquals(0, ItineraryPlanner.driveMinutes(0));
        assertEquals(5, ItineraryPlanner.driveMinutes(0.5), "太近也要 5 分钟");
        assertEquals(24, ItineraryPlanner.driveMinutes(10.0));
        assertEquals(120, ItineraryPlanner.driveMinutes(50.0));
    }

    @Test
    void 开放时间解析兼容多种分隔符() {
        assertEquals(540, ItineraryPlanner.parseWindow("09:00-17:00")[0]);
        assertEquals(1020, ItineraryPlanner.parseWindow("09:00-17:00")[1]);
        assertEquals(540, ItineraryPlanner.parseWindow("09:00 ~ 17:00")[0]);
        assertEquals(540, ItineraryPlanner.parseWindow("09:00—17:00")[0]);
        assertNull(ItineraryPlanner.parseWindow("全天开放"));
        assertNull(ItineraryPlanner.parseWindow(""));
        assertNull(ItineraryPlanner.parseWindow("17:00-09:00"), "跨夜区间视为不可解析");
    }

    @Test
    void 时钟格式化处理跨日进位() {
        assertEquals("09:00", ItineraryPlanner.formatClock(540));
        assertEquals("00:30", ItineraryPlanner.formatClock(24 * 60 + 30));
    }

    @Test
    void 直线距离带绕行系数放大() {
        // 南京到上海约 270km 直线
        double direct = ItineraryPlanner.haversineKm(32.06, 118.79, 31.23, 121.47);
        assertTrue(direct > 230 && direct < 300, "实际=" + direct);
        assertEquals(1.25, ItineraryPlanner.ROAD_DETOUR_FACTOR);
    }
}
