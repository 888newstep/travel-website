package travel.route.service.support;

import com.graphhopper.GHRequest;
import com.graphhopper.GHResponse;
import com.graphhopper.GraphHopper;
import com.graphhopper.config.Profile;
import com.graphhopper.config.CHProfile;
import com.graphhopper.json.Statement;
import com.graphhopper.util.CustomModel;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import jakarta.annotation.PreDestroy;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * 街道级真路网服务（热点城市包 P2 第一块砖）。
 *
 * <p>设计（与"给不存在的输入写代码"划清界限）：
 * <ul>
 *   <li>OSM PBF 文件存在（travel.roadnet.osm-path）→ 启动时导入 + CH 预处理（ car 快速查询），
 *       roadDistanceKm 返回真实路网最短距离，毫秒级</li>
 *   <li>文件缺失 → available=false，roadDistanceKm 返回 -1，调用方优雅降级到坐标近似
 *       （分层规划的粗排允许近似，这正是度量误差实验 P90 结论的落地位置）</li>
 *   <li>城市包语义：一个实例对应一个城市的 PBF；多城扩展开箱即换（数据包即配置）</li>
 *   <li>距离缓存：{@link RoadDistanceCache}，天级 TTL + 11m 网格 + 无向规范化，
 *       城内 Top 1000 POI 两两预热后命中率可达 90%+（README 规模目标）</li>
 * </ul>
 */
@Service
public class RoadNetworkService {

    private static final Logger log = LoggerFactory.getLogger(RoadNetworkService.class);

    private final GraphHopper hopper;
    private final boolean available;
    private final boolean cacheEnabled;
    private final RoadDistanceCache cache;

    public RoadNetworkService(
            @Value("${travel.roadnet.osm-path:}") String osmPath,
            @Value("${travel.roadnet.graph-cache:./graph-cache}") String graphCache,
            @Value("${travel.roadnet.cache-enabled:true}") boolean cacheEnabled,
            @Value("${travel.roadnet.cache-ttl-hours:24}") long cacheTtlHours,
            @Value("${travel.roadnet.cache-max-entries:200000}") int cacheMaxEntries) {
        GraphHopper h = null;
        boolean ok = false;
        if (osmPath != null && !osmPath.isBlank() && Files.exists(Path.of(osmPath))) {
            try {
                h = new GraphHopper();
                h.setOSMFile(osmPath);
                h.setGraphHopperLocation(graphCache);
                // GH 9.x：weighting=fastest 已被废弃，必须用 custom + CustomModel 表达
                // （GH 明确要求：用 custom model 降权 road_access == DESTINATION）
                // road_access 是 CustomModel 依赖的编码值，必须显式声明，否则导入报
                // "Encoded values missing: road_access"
                h.setEncodedValuesString("road_access, car_average_speed");
                CustomModel carModel = new CustomModel();
                // GH 要求 speed/priority 各至少一条初始语句；speed 保持 1 倍（用编码器默认限速）
                // GH 表达式编译器：首个 block 必须是无条件语句，或由 if/else 成块闭合
                carModel.addToSpeed(Statement.If("true", Statement.Op.LIMIT, "car_average_speed"));
                carModel.addToPriority(Statement.If("road_access == DESTINATION", Statement.Op.MULTIPLY, "0"));
                carModel.addToPriority(Statement.Else(Statement.Op.MULTIPLY, "1"));
                h.setProfiles(new Profile("car").setCustomModel(carModel));
                h.getCHPreparationHandler()
                        .setCHProfiles(new CHProfile("car"));
                h.importOrLoad();
                ok = true;
                log.info("路网服务就绪: osm={}, 节点数={}", osmPath, h.getBaseGraph().getNodes());
            } catch (Exception e) {
                log.error("路网加载失败，降级坐标近似: {}", e.getMessage(), e);
                if (h != null) h.close();
                h = null;
            }
        } else {
            log.info("未配置路网数据(travel.roadnet.osm-path={})，路网服务降级，走坐标近似", osmPath);
        }
        this.hopper = h;
        this.available = ok;
        this.cacheEnabled = cacheEnabled;
        this.cache = new RoadDistanceCache(Math.max(0, cacheTtlHours) * 3_600_000L, cacheMaxEntries);
        if (cacheEnabled) {
            log.info("路网距离缓存已启用: ttl={}h, maxEntries={}", cacheTtlHours, cacheMaxEntries);
        }
    }

    public boolean isAvailable() {
        return available;
    }

    /**
     * 真实路网驾车距离（km），带缓存。
     *
     * @return 距离；路网不可用或查询失败返回 -1（调用方降级坐标近似）
     */
    public double roadDistanceKm(double lat1, double lon1, double lat2, double lon2) {
        if (!available) {
            return -1;
        }
        if (cacheEnabled) {
            return cache.getOrLoad(lat1, lon1, lat2, lon2, () -> query(lat1, lon1, lat2, lon2));
        }
        return query(lat1, lon1, lat2, lon2);
    }

    private double query(double lat1, double lon1, double lat2, double lon2) {
        try {
            GHRequest req = new GHRequest(lat1, lon1, lat2, lon2)
                    .setProfile("car")
                    .setLocale("zh_CN");
            GHResponse rsp = hopper.route(req);
            if (rsp.hasErrors()) {
                log.debug("路网查询失败(可能超出图范围): {}", rsp.getErrors());
                return -1;
            }
            return rsp.getBest().getDistance() / 1000.0;
        } catch (Exception e) {
            log.warn("路网查询异常: {}", e.getMessage());
            return -1;
        }
    }

    /** 缓存统计（运维观测用）。 */
    public String cacheStats() {
        return cache.stats();
    }

    public double cacheHitRate() {
        return cache.hitRate();
    }

    public void clearCache() {
        cache.clear();
    }

    @PreDestroy
    void close() {
        if (hopper != null) {
            hopper.close();
        }
        log.info("路网服务关闭: {}", cache.stats());
    }
}
