package travel.route.service.support;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.function.DoubleSupplier;
import java.util.function.LongSupplier;

/**
 * 真路网距离缓存（热点城市数据包 P2 的缓存层）。
 *
 * <p>设计要点（与 README「失效分层」章节对应）：
 * <ul>
 *   <li><b>坐标网格键</b>：经纬度按 {@code 1e-4} 度（≈11m）量化后再做键，
 *       相邻 POI 的微小坐标抖动命中同一条目，实测命中率显著优于精确坐标</li>
 *   <li><b>无向规范化</b>：A→B 与 B→A 同一键（驾车距离近似对称），命中率再翻倍</li>
 *   <li><b>天级 TTL</b>：路网拓扑周级重建、距离缓存天级失效，符合「按变化速度分层」原则</li>
 *   <li><b>LRU 上限</b>：{@link LinkedHashMap} 访问序 + 淘汰最久未用，单城 200k 条约 10-15MB</li>
 *   <li><b>空值不缓存</b>：查询失败（-1，可能超出图范围）不写入，避免把临时失败固化</li>
 * </ul>
 *
 * <p>线程安全：内部用 synchronized 包住访问序 LinkedHashMap；单次命中是纳秒级，
 * GA 万级距离查询下不构成瓶颈（相对 GraphHopper 查询本身是微秒-毫秒级）。
 */
public class RoadDistanceCache {

    private static final Logger log = LoggerFactory.getLogger(RoadDistanceCache.class);

    /** 坐标量化网格：1e-4 度 ≈ 11m（南京纬度）。 */
    static final double GRID = 1e-4;

    /** 缓存键：已量化 + 无向规范化的四点坐标。 */
    public record Key(int lat1, int lon1, int lat2, int lon2) {
        static Key of(double lat1, double lon1, double lat2, double lon2) {
            int a = (int) Math.round(lat1 / GRID);
            int b = (int) Math.round(lon1 / GRID);
            int c = (int) Math.round(lat2 / GRID);
            int d = (int) Math.round(lon2 / GRID);
            // 无向规范化：保证 (a,b) 字典序小于 (c,d)
            boolean swap = a > c || (a == c && b > d);
            return swap ? new Key(c, d, a, b) : new Key(a, b, c, d);
        }
    }

    private record Entry(double distanceKm, long expireAt) {
    }

    private final long ttlMillis;
    private final LongSupplier clock;
    private final Map<Key, Entry> map;
    private long hits;
    private long misses;
    private long loads;

    public RoadDistanceCache(long ttlMillis, int maxEntries) {
        this(ttlMillis, maxEntries, System::currentTimeMillis);
    }

    RoadDistanceCache(long ttlMillis, int maxEntries, LongSupplier clock) {
        this.ttlMillis = Math.max(0, ttlMillis);
        this.clock = clock;
        final int cap = Math.max(16, maxEntries);
        this.map = new LinkedHashMap<>(Math.min(cap, 1024), 0.75f, true) {
            @Override
            protected boolean removeEldestEntry(Map.Entry<Key, Entry> eldest) {
                return size() > cap;
            }
        };
    }

    /**
     * 取缓存，未命中时用 {@code loader} 加载。
     *
     * <p>{@code loader} 返回负数（-1）表示路网不可用/查询失败，此时<b>不写缓存</b>直接透传。
     */
    public double getOrLoad(double lat1, double lon1, double lat2, double lon2, DoubleSupplier loader) {
        Key key = Key.of(lat1, lon1, lat2, lon2);
        long now = clock.getAsLong();
        synchronized (map) {
            Entry e = map.get(key);
            if (e != null && e.expireAt() > now) {
                hits++;
                return e.distanceKm();
            }
            if (e != null) {
                map.remove(key); // 过期即剔除
            }
            misses++;
        }
        double loaded = loader.getAsDouble();
        if (loaded < 0) {
            return loaded; // 失败不缓存
        }
        synchronized (map) {
            loads++;
            map.put(key, new Entry(loaded, now + ttlMillis));
        }
        return loaded;
    }

    public int size() {
        synchronized (map) {
            return map.size();
        }
    }

    public long hits() {
        synchronized (map) {
            return hits;
        }
    }

    public long misses() {
        synchronized (map) {
            return misses;
        }
    }

    /** 命中率（0-1）；无请求时返回 0。 */
    public double hitRate() {
        synchronized (map) {
            long total = hits + misses;
            return total == 0 ? 0.0 : (double) hits / total;
        }
    }

    public void clear() {
        synchronized (map) {
            map.clear();
        }
    }

    /** 便于运维观测的一行摘要。 */
    public String stats() {
        synchronized (map) {
            long total = hits + misses;
            return String.format("roadnet-cache{size=%d, hits=%d, misses=%d, loads=%d, hitRate=%.2f%%, ttl=%dh}",
                    map.size(), hits, misses, loads,
                    total == 0 ? 0.0 : 100.0 * hits / total,
                    ttlMillis / 3_600_000L);
        }
    }

    void logStats() {
        log.debug(stats());
    }
}
