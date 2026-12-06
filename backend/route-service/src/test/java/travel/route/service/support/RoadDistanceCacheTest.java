package travel.route.service.support;

import org.junit.jupiter.api.Test;

import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RoadDistanceCacheTest {

    private static final long TTL = 60_000L;

    @Test
    void secondCallHitsCache() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000);
        AtomicInteger loads = new AtomicInteger();
        double d1 = cache.getOrLoad(32.0600, 118.7800, 32.0800, 118.8000, () -> {
            loads.incrementAndGet();
            return 12.5;
        });
        double d2 = cache.getOrLoad(32.0600, 118.7800, 32.0800, 118.8000, () -> {
            loads.incrementAndGet();
            return 99.9;
        });
        assertEquals(12.5, d1, 1e-9);
        assertEquals(12.5, d2, 1e-9, "第二次应命中缓存");
        assertEquals(1, loads.get());
        assertEquals(1, cache.hits());
        assertEquals(1, cache.misses());
        assertEquals(0.5, cache.hitRate(), 1e-9);
    }

    @Test
    void directionIsNormalized() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000);
        AtomicInteger loads = new AtomicInteger();
        double ab = cache.getOrLoad(32.0600, 118.7800, 32.0800, 118.8000,
                () -> { loads.incrementAndGet(); return 7.0; });
        double ba = cache.getOrLoad(32.0800, 118.8000, 32.0600, 118.7800,
                () -> { loads.incrementAndGet(); return 8.0; });
        assertEquals(7.0, ab, 1e-9);
        assertEquals(7.0, ba, 1e-9, "反向查询应命中同一条目");
        assertEquals(1, loads.get());
    }

    @Test
    void gridQuantizationMergesNearbyPoints() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000);
        AtomicInteger loads = new AtomicInteger();
        cache.getOrLoad(32.06000, 118.78000, 32.08000, 118.80000,
                () -> { loads.incrementAndGet(); return 5.0; });
        // 抖动 ~1e-5 度（≈1m），仍落在同一网格
        cache.getOrLoad(32.06001, 118.78001, 32.08001, 118.80001,
                () -> { loads.incrementAndGet(); return 6.0; });
        assertEquals(1, loads.get(), "11m 网格内抖动应视为同一键");
    }

    @Test
    void doesNotCacheFailure() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000);
        AtomicInteger loads = new AtomicInteger();
        double r1 = cache.getOrLoad(32.06, 118.78, 32.08, 118.80, () -> {
            loads.incrementAndGet();
            return -1;
        });
        double r2 = cache.getOrLoad(32.06, 118.78, 32.08, 118.80, () -> {
            loads.incrementAndGet();
            return 3.3;
        });
        assertEquals(-1, r1, 1e-9);
        assertEquals(3.3, r2, 1e-9, "失败不缓存，下次应重新加载");
        assertEquals(2, loads.get());
        assertEquals(1, cache.size(), "失败值不写入，只有第二次的成功值进缓存");
    }

    @Test
    void expiresAfterTtl() {
        AtomicLong now = new AtomicLong(1_000_000L);
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000, now::get);
        AtomicInteger loads = new AtomicInteger();
        cache.getOrLoad(32.06, 118.78, 32.08, 118.80, () -> { loads.incrementAndGet(); return 1.0; });
        now.addAndGet(TTL + 1);
        double cached = cache.getOrLoad(32.06, 118.78, 32.08, 118.80,
                () -> { loads.incrementAndGet(); return 2.0; });
        assertEquals(2.0, cached, 1e-9, "TTL 到期后应重新加载");
        assertEquals(2, loads.get());
    }

    @Test
    void evictsLeastRecentlyUsedWhenFull() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 16);
        for (int i = 0; i < 100; i++) {
            double base = 32.0 + i * 0.01;
            cache.getOrLoad(base, 118.0, base, 118.01, () -> 1.0);
        }
        assertTrue(cache.size() <= 16, "容量上限应生效，实际=" + cache.size());
    }

    @Test
    void statsFormatReadable() {
        RoadDistanceCache cache = new RoadDistanceCache(TTL, 1000);
        cache.getOrLoad(32.06, 118.78, 32.08, 118.80, () -> 1.0);
        String s = cache.stats();
        assertTrue(s.contains("roadnet-cache"), s);
        assertTrue(s.contains("ttl=0h"), s);
    }
}
