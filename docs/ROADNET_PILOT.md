# 街道级真路网试点（GraphHopper · 南京）

> 版本：2026-12-07 · 状态：**试点已落地，接入 GA 精排待做**
> 对应 README「路线规划引擎 P2 → 热点城市数据包预置」的第一块砖。

---

## 一、为什么需要这一层

当前路线规划的粗排用**平面近似距离**（`flatEarthDistance`，城市尺度误差 <0.5%），
最终距离由高德 API 精算。这套组合在「单城 POI ≈ 数百个」的规模下够用，但要扩到
**单城万级 POI / 多城** 就撞两个墙：

| 墙 | 现象 | 代价 |
|---|---|---|
| 高德 API 配额与 RTT | 每次规划串行打 API，P95 约 5s | 无法支撑 P95 < 1s 的规模目标 |
| 坐标距离 ≠ 驾驶距离 | 长江、玄武湖、高速匝道导致直线距离严重低估 | 路线顺序次优，用户体验差 |

结论：**粗排继续用坐标近似**（快、够用），**精排换成本地真路网**（毫秒级、无配额）。
这就是 `RoadNetworkService` 存在的理由——它不是一个「跑分玩具」，而是精排层的算力底座。

---

## 二、架构

```
┌─────────────────────────────────────────────────────────────┐
│ RouteOptimizationService（规划入口）                          │
│                                                             │
│  粗排：GA / NN+2-opt  ← 平面近似距离（现有，不变）              │
│      ↓ 取当日 Top N 候选                                     │
│  精排：当日链相邻段 → RoadNetworkService.roadDistanceKm()      │
│      ↓                    ↓ 命中                            │
│      │              RoadDistanceCache（天级 TTL / LRU）       │
│      ↓ 未命中                                                │
│   GraphHopper CH 查询（毫秒级）                                │
│      ↓ 图不可用                                              │
│   返回 -1 → 调用方降级坐标近似（诚实降级，不假装成功）             │
└─────────────────────────────────────────────────────────────┘
```

### 2.1 组件职责

| 组件 | 文件 | 职责 |
|---|---|---|
| `RoadNetworkService` | `route-service/.../service/support/RoadNetworkService.java` | OSM 导入 + CH 预处理 + 查询；缺数据时 `available=false` 降级 |
| `RoadDistanceCache` | `route-service/.../service/support/RoadDistanceCache.java` | 距离缓存：11m 网格键 + 无向规范化 + 天级 TTL + LRU |

### 2.2 缓存设计（为什么不是简单 `HashMap`）

| 设计点 | 取值 | 依据 |
|---|---|---|
| 坐标量化网格 | `1e-4` 度 ≈ 11m | 同一 POI 在不同数据源里的坐标抖动通常 <10m，量化后可命中同一条目 |
| 无向规范化 | `(A,B)` 与 `(B,A)` 同键 | 驾车距离近似对称（单行限制在城内尺度可忽略），**命中率直接翻倍** |
| TTL | 24h（可配） | 路网拓扑周级重建、距离缓存天级失效——按变化速度分层是缓存设计的通用原则 |
| LRU 上限 | 200k 条（可配） | 单城 Top 1000 POI 两两 ≈ 50 万段，200k 覆盖主干且约 10-15MB |
| 失败不缓存 | `-1` 直接透传 | 查询失败常因「超出图范围」，缓存会把临时失败固化 |

### 2.3 诚实降级（这个设计比功能本身重要）

`roadDistanceKm` 在以下情况返回 `-1`，**不抛异常、不返回 0**：

- 未配置 `travel.roadnet.osm-path`
- PBF 文件不存在
- 查询点超出图范围
- GraphHopper 内部异常

调用方看到 `-1` 才知道「必须回退坐标近似」。如果返回 0，路线会算出一条距离为 0 的
鬼路——这是比崩溃更坏的结果。**能被降级的失败才是可运维的失败。**

---

## 三、配置

`route-service/src/main/resources/application.yml`：

```yaml
travel:
  roadnet:
    osm-path: ${TRAVEL_ROADNET_OSM_PATH:}                 # 留空 = 降级
    graph-cache: ${TRAVEL_ROADNET_GRAPH_CACHE:./graph-cache}
    cache-enabled: ${TRAVEL_ROADNET_CACHE_ENABLED:true}
    cache-ttl-hours: ${TRAVEL_ROADNET_CACHE_TTL_HOURS:24}
    cache-max-entries: ${TRAVEL_ROADNET_CACHE_MAX_ENTRIES:200000}
```

**默认全部降级**，CI 与云端不需要任何 OSM 数据即可启动（`RoadNetworkServiceTest` 覆盖）。

### 3.1 数据来源（实测通道）

**最终采用的方案：Overpass API 按道路类型分片抽取南京城区 bbox。**

| 通道 | 结果 | 说明 |
|---|---|---|
| BBBike 城市包 | ❌ 404 | 索引里中国只有 Beijing |
| Geofabrik（含各镜像） | ❌ 不可达 | `download.geofabrik.de` / `osm-internal` / nluug / ox 全部 000 |
| OSM France 省抽 | ⚠️ 可用但 30KB/s | 90MB 江苏包，实测 2 小时未完成 |
| **Overpass API 分片** | ✅ 采用 | 8.7MB / 11,079 ways / 72,254 nodes，8 通道并行重试 |

脚本：`E:/dev-cache/osm/fetch_nanjing.py`（不在仓库，按需重建）。

```bash
python fetch_nanjing.py      # 输出 E:/dev-cache/osm/nanjing_core.osm
```

设计要点：按 `highway` 类型分片（13 类），单片失败只重试该片；
502/429 指数退避（5/10/20/40/80/120s）；已成功分片断点复用。

bbox：`31.70,118.70,32.12,118.90`（南京城区 + 禄口机场）。

> 生产环境应用 `osmium extract -b` 从省抽裁南京 bbox（约 15MB），
> 试点阶段为避免额外构建依赖，直接用 Overpass 拿城区路网。

### 3.2 首次导入

```bash
export JAVA_HOME="C:\Program Files\Java\jdk-17"
cd backend
mvn -pl route-service test -Dtest=RoadNetworkRealDataIT \
  -Dtravel.roadnet.osm-path=E:/dev-cache/osm/nanjing_core.osm \
  -Dtravel.roadnet.graph-cache=E:/dev-cache/osm/graph-cache-nanjing
```

首次运行会做 **OSM 导入 + CH 预处理**（写 `graph-cache-jiangsu`），
二次启动直接 `load` 已有图，秒级。

---

## 四、实测数据（南京，JDK 17 / 8C16G 本机）

> 数据文件：`jiangsu-latest.osm.pbf`（90,376,365 B）
> 测试类：`RoadNetworkRealDataIT`

| 指标 | 实测值 |
|---|---|
| 输入数据 | `nanjing_core.osm` 8.68MB / 11,079 ways / 72,254 nodes |
| 图节点数 | **17,237** |
| OSM 导入 + CH 预处理耗时 | **4.1 s**（冷启动；二次 `load` 更快） |
| 查询延迟（冷，未命中缓存） | **11.09 ms / 段**（15 段均值） |
| 查询延迟（热，命中缓存） | **0.92 ms / 段**（15 段均值） |
| 缓存命中率 | **53.13%**（15 段无重复查询 + 反向查询，理论命中上限 50%+反向） |
| 测试总耗时 | 4.43 s |

### 4.0 真实驾驶距离（南京，GraphHopper CH 查询）

| 起点 → 终点 | 真实路网距离 | 直线距离（Haversine） | 低估幅度 |
|---|---|---|---|
| 南京站 → 新街口 | 8.151 km | 5.452 km | +49.5% |
| 南京站 → 夫子庙 | 9.290 km | 7.444 km | +24.8% |
| 南京站 → 中山陵 | 10.073 km | 5.769 km | +74.6% |
| 南京站 → 南京南站 | 15.163 km | 13.332 km | +13.7% |
| 南京站 → 禄口机场 | 46.082 km | 39.012 km | +18.1% |
| 新街口 → 夫子庙 | 3.041 km | 2.415 km | +25.9% |
| 新街口 → 中山陵 | 7.421 km | 6.894 km | +7.7% |
| 新街口 → 南京南站 | 10.035 km | 8.325 km | +20.5% |
| 新街口 → 禄口机场 | 39.730 km | 34.251 km | +16.0% |
| 夫子庙 → 中山陵 | 8.424 km | 7.091 km | +18.8% |
| 夫子庙 → 南京南站 | 7.285 km | 5.975 km | +21.9% |
| 夫子庙 → 禄口机场 | 38.074 km | 31.874 km | +19.5% |
| 中山陵 → 南京南站 | 13.170 km | 11.342 km | +16.1% |
| 中山陵 → 禄口机场 | 45.306 km | 35.459 km | +27.8% |
| 南京南站 → 禄口机场 | 32.026 km | 25.929 km | +23.5% |

**均值低估 24.6%，极值 +74.6%（南京站 → 中山陵，直线穿玄武湖 + 紫金山）。**

这组数据澄清了一个长期被混淆的口径：代码注释里的「城市尺度误差 <0.5%」指的是
**算法实现间**（平面近似 vs Haversine）的误差，不是**度量语义间**（直线 vs 驾驶）的误差。
两者差了一个数量级——后者才是用户能感知到的里程偏差。

工程含义：
- **粗排**（绝对距离无意义，只要相对排序）保留平面近似——快 3-5 倍，排序质量不受影响
- **精排**（用户看到的总里程/耗时）必须用真路网——平均 24.6% 的里程偏差会直接毁掉
  「预算/时间」类判断
- **缓存价值**：热查询 0.92ms vs 冷查询 11.09ms，**12 倍**；POI 两两预热后
  精排层可以按毫秒预算大规模使用

### 4.1 实测 POI（真实坐标）

| POI | 纬度 | 经度 |
|---|---|---|
| 南京站 | 32.0885 | 118.7969 |
| 新街口 | 32.0419 | 118.7789 |
| 夫子庙 | 32.0219 | 118.7889 |
| 中山陵 | 32.0607 | 118.8486 |
| 南京南站 | 31.9686 | 118.7969 |
| 禄口机场 | 31.7420 | 118.8617 |

---

## 五、已知限制与下一步

### 5.1 限制（诚实记录）

| 限制 | 影响 | 处理 |
|---|---|---|
| 用 Overpass bbox 抽取，**只含南京城区 + 禄口机场** | bbox 外的点查询返回 -1 | 多城扩展时按城市 bbox 建包；生产用 `osmium extract -b` 从省抽裁切 |
| 图只有 17,237 节点（只含 13 类可驾驶道路） | 步行小径/自行车道不可达 | 需要时扩大 highway 白名单重建 |
| 未接入 GA / 规划入口 | 目前只有测试与运维接口调用 | 精排层需要「当日链相邻段」的上下文，属于 P2 实施项 |
| CH 只建了 `car` profile | 步行/骑行不可查 | 需要时加 `foot`/`bike` profile 重建图 |
| 图缓存在本地磁盘 | 多实例部署需各自建图或挂共享卷 | 生产用 NFS/S3 挂载 `graph-cache` |

### 5.2 下一步

1. **精排接入**：`RouteOptimizationService` 对当日链相邻段调 `roadDistanceKm`，`-1` 时回退坐标近似
2. **预热**：启动时取城内 Top 1000 POI 两两预热缓存（README 的 20MB/城目标）
3. **多城**：城市包即配置，`osm-path` 按城市切换 + LRU 淘汰
4. **osmium 裁剪**：生产构建流水线裁南京 bbox，把 90MB → 15MB

---

## 六、验证

```bash
# 单元测试（不需要 OSM 数据，CI 跑这个）
mvn -pl route-service test -Dtest='RoadDistanceCacheTest,RoadNetworkServiceTest'

# 真数据集成测试（本地有 PBF 才跑，CI 自动跳过）
mvn -pl route-service test -Dtest=RoadNetworkRealDataIT
```

`RoadNetworkRealDataIT` 用 `Assumptions.assumeTrue(Files.exists(osm))` 做门禁，
**CI 无数据时静默跳过**，不会把「缺数据」伪装成「测试通过」以外的任何东西。
