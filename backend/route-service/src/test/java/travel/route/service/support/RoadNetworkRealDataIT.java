package travel.route.service.support;

import org.junit.jupiter.api.Assumptions;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 真路网集成测试（需本地 OSM 抽取，缺数据自动跳过，保证 CI 不受影响）。
 *
 * <p>运行方式：
 * <pre>
 *   mvn -pl route-service test -Dtest=RoadNetworkRealDataIT \
 *       -Dtravel.roadnet.osm-path=E:/dev-cache/osm/jiangsu-latest.osm.pbf \
 *       -Dtravel.roadnet.graph-cache=E:/dev-cache/osm/graph-cache-jiangsu
 * </pre>
 *
 * <p>南京实测点（真实 POI 坐标）：
 * 南京站、新街口、夫子庙、中山陵、南京南站、禄口机场。
 */
class RoadNetworkRealDataIT {

    private static final String OSM = System.getProperty("travel.roadnet.osm-path",
            "E:/dev-cache/osm/jiangsu-latest.osm.pbf");
    private static final String CACHE = System.getProperty("travel.roadnet.graph-cache",
            "E:/dev-cache/osm/graph-cache-jiangsu");

    /** 南京 POI：名称 + 纬度 + 经度。 */
    private record Poi(String name, double lat, double lon) {
    }

    private static final List<Poi> NANJING = List.of(
            new Poi("南京站", 32.0885, 118.7969),
            new Poi("新街口", 32.0419, 118.7789),
            new Poi("夫子庙", 32.0219, 118.7889),
            new Poi("中山陵", 32.0607, 118.8486),
            new Poi("南京南站", 31.9686, 118.7969),
            new Poi("禄口机场", 31.7420, 118.8617)
    );

    @Test
    @DisplayName("南京真实路网：导入 + CH + 查询延迟 + 缓存命中")
    void nanjingRealRoadNetwork() {
        Assumptions.assumeTrue(Files.exists(Path.of(OSM)),
                "缺少 OSM 数据，跳过（CI 正常）: " + OSM);

        long t0 = System.currentTimeMillis();
        RoadNetworkService svc = new RoadNetworkService(OSM, CACHE, true, 24, 200_000);
        long importMs = System.currentTimeMillis() - t0;

        assertTrue(svc.isAvailable(), "南京数据应可加载");
        System.out.printf("[REAL] 导入+CH 耗时: %d ms (%.1f s)%n", importMs, importMs / 1000.0);

        // 冷查询（首次打图）
        List<Double> cold = new ArrayList<>();
        long coldStart = System.nanoTime();
        for (int i = 0; i < NANJING.size(); i++) {
            for (int j = i + 1; j < NANJING.size(); j++) {
                Poi a = NANJING.get(i);
                Poi b = NANJING.get(j);
                double d = svc.roadDistanceKm(a.lat(), a.lon(), b.lat(), b.lon());
                cold.add(d);
                System.out.printf("[REAL] %s -> %s = %.3f km%n", a.name(), b.name(), d);
                assertTrue(d > 0, "南京市内两点应有正距离: " + a.name() + "->" + b.name());
            }
        }
        long coldNs = System.nanoTime() - coldStart;
        System.out.printf("[REAL] 冷查询 %d 段, 平均 %.2f ms/段%n",
                cold.size(), coldNs / 1e6 / cold.size());

        // 热查询（全部命中缓存）
        long hotStart = System.nanoTime();
        for (int i = 0; i < NANJING.size(); i++) {
            for (int j = i + 1; j < NANJING.size(); j++) {
                Poi a = NANJING.get(i);
                Poi b = NANJING.get(j);
                double d = svc.roadDistanceKm(a.lat(), a.lon(), b.lat(), b.lon());
                assertTrue(d > 0);
            }
        }
        long hotNs = System.nanoTime() - hotStart;
        System.out.printf("[REAL] 热查询 %d 段, 平均 %.4f ms/段%n",
                cold.size(), hotNs / 1e6 / cold.size());
        System.out.println("[REAL] " + svc.cacheStats());

        assertTrue(svc.cacheHitRate() >= 0.5, "重复查询命中率应 ≥50%，实际=" + svc.cacheHitRate());

        // 反向查询应命中同一条目（无向规范化）
        double forward = svc.roadDistanceKm(NANJING.get(0).lat(), NANJING.get(0).lon(),
                NANJING.get(1).lat(), NANJING.get(1).lon());
        double backward = svc.roadDistanceKm(NANJING.get(1).lat(), NANJING.get(1).lon(),
                NANJING.get(0).lat(), NANJING.get(0).lon());
        assertEquals(forward, backward, 1e-9, "无向规范化：正反向应同值");

        svc.close();
    }
}
