# 智慧旅游工程化展示项目

[English](README_EN.md) | 中文

面向**秋招答辩、企业与学校技术交流**的全栈项目，重点展示 Spring Boot 微服务、JWT 鉴权、HTTP 幂等、并发一致性、高德真实交通、RabbitMQ 可靠通知和 JMeter 可复现压测；企业级基建覆盖全链路 traceId、Prometheus/Grafana 监控、网关限流、优雅停机与 self-hosted runner 一键 CD。它不是已经商业化运营的旅游平台，因此文档会明确区分已验证能力、外部条件能力和未实现能力。

[![CI/CD Pipeline](https://github.com/888newstep/travel-website/actions/workflows/ci.yml/badge.svg)](https://github.com/888newstep/travel-website/actions/workflows/ci.yml)
[![CodeQL](https://github.com/888newstep/travel-website/actions/workflows/codeql.yml/badge.svg)](https://github.com/888newstep/travel-website/actions/workflows/codeql.yml)
[![CD Deploy](https://github.com/888newstep/travel-website/actions/workflows/deploy.yml/badge.svg)](https://github.com/888newstep/travel-website/actions/workflows/deploy.yml)
[![tests](https://img.shields.io/badge/tests-348%20passing-brightgreen.svg)](docs/enterprise-upgrade-plan.md)
[![Release v1.0.0](https://img.shields.io/github/v/release/888newstep/travel-website?label=release&color=blue)](https://github.com/888newstep/travel-website/releases)
<!-- 社交证明徽章（stars/forks/commit-activity/last-commit/repo-size/code-size）已按低星策略隐藏：
     星数 >50 后恢复；模板在 git 历史 43a984f 的前一版 README（99728da） -->
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-4caf50.svg)](https://github.com/888newstep/travel-website/pulls)
[![JDK 21](https://img.shields.io/badge/JDK-21-blue.svg)](https://adoptium.net/)
[![Spring Boot 3.5.16](https://img.shields.io/badge/Spring%20Boot-3.5.16-green.svg)](https://spring.io/projects/spring-boot)
[![React 19](https://img.shields.io/badge/React-19-61dafb.svg)](https://react.dev/)
[![Redis](https://img.shields.io/badge/Redis-7-DC382D.svg)](https://redis.io/)
[![RabbitMQ](https://img.shields.io/badge/RabbitMQ-3.13-FF6600.svg)](https://www.rabbitmq.com/)
[![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C.svg)](https://prometheus.io/)
[![Grafana](https://img.shields.io/badge/Grafana-Dashboard-F46800.svg)](https://grafana.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose%20Deploy-2496ED.svg)](deploy/docker-compose.yml)
[![License](https://img.shields.io/badge/License-Apache%202.0-orange.svg)](LICENSE)

> **范围约束**：不使用 Milvus；不加入短信计费、余额或账单；交通数据只接受项目配置的高德 API 结果；RabbitMQ 使用云端实例，Win11 本机运行 MySQL、Redis 和 JMeter。

## 当前验收快照

| 项目 | 结果 |
|------|------|
| 后端全量测试 | 320 tests，0 failure，0 error，0 skipped |
| 路线收藏同键幂等 | 100 并发仅 1 次业务执行，99 个处理中 409，最终 1 条记录 |
| 景点点评 UPSERT | 100 并发全部 HTTP 200，最终同一点评 ID、1 条记录 |
| 路线评论点赞 | 100 用户并发，最终点赞数和行为记录数均为 100 |
| 路线优化 | 100 个不同幂等键全部 HTTP 200，仅 1 次真实变更，历史 1 条 |
| Redis 故障 | 幂等写请求 fail-closed 返回 HTTP 503，数据库不新增重复记录 |
| 高德真实外呼 | 两点驾车返回 161 个实时路况分段；三点途经点规划返回 55 个导航步骤 |
| 云 RabbitMQ | 真实发布消费、重复幂等、retry/DLQ、回放、重启、断连恢复和 100 消息并发均通过 |
| 餐厅数据 | 93 → 483 家（`import_restaurants_amap.py` 按城补 26 家），每城 31-34 家；南京页 32 张卡全渲染、图片 32/32 加载成功 |
| 餐厅图片 | 483 家中 384 家真实门店照、16 家定制示意卡、其余外链兜底，同城无重复 |
| 跨城接驳 | 南京→北京：自驾 996 km / 10 h57m，公共交通 12 h52m / ¥150，均由高德实时计算 |
| 真实路网 | 南京路线的段间距离来源为 `ROAD_NETWORK`（明孝陵→中山陵 3.52 km）；同一条 plan 接口二次响应 69 ms |
| JDK 21 升级 | 编译目标 17 → 21（`--release 21`），全量 386 用例 0 失败；部署后 5 个服务接口全 200、路网仍出数，日志无 `--add-opens` 警告 |
| 图像识别 | 上传 `rest-13.png` 走 `POST /ai/image-analysis/upload`：响应头 `multipart/form-data; boundary=...`、HTTP 200，识别出「炊烟时代（步行街店）/ 长沙 · 湘菜」；伪装成 image/png 的文本文件返回 4006 |

完整数据和日志索引见 [验收证据索引](backend/docs/showcase/EVIDENCE_INDEX.md)。
### 用户定位（就近城市）

首页与推荐流默认城市不再硬编码，而是跟随用户实际位置：

| 环节 | 实现 |
|------|------|
| 前端 | `useUserCity`（模块级状态 + `useSyncExternalStore`）+ `CityLocateButton`，**只有在用户点击时才请求定位** |
| 接口 | `GET /api/cities/nearest?longitude=&latitude=` → 高德逆地理拿到省市级 → 与平台城市表匹配 |
| 降级 | 逆地理不可用（配额/网络）→ 按坐标取最近城市中心，`source=NEAREST_CITY`；再不行由前端回落到默认城市 |
| 隐私 | 只返回城市，坐标不落库、不持久化；拒绝授权时页面用默认城市照常工作 |
| 持久化 | 只把 `{cityId, name, source}` 存 localStorage，手动切换城市同样写回全局 |

配套：`deploy/scripts/enrich_attractions_amap.py` 用高德 POI 把景点记录换成真实数据
（图片/评分/开放时间/地址/坐标），97/100 命中，未匹配的保留种子值并在 SQL 末尾列出。

### 行程计划（路线详情）

`GET /api/routes/{id}/plan` 把一条已保存的路线摊平成可展示的时间轴，四个维度都由后端现算，前端不做二次推算：

| 维度 | 实现 |
|------|------|
| 时间 | 09:00 出发、每站默认游览 90 分钟；早于开门时间自动等待，晚于闭馆时间给出提示（`ItineraryPlanner`） |
| 距离 | GraphHopper 真实路网里程优先；图未覆盖的城市退化为 Haversine × 1.25 绕行系数，并在响应里标注 `distanceSource=HAVERSINE` |
| 天气 | 高德 forecast（未来 4 天）按天对齐，超出范围的日期返回空并在 `notes` 说明 |
| 预算 | 门票 = 景点票价；餐饮 150 元/人/天；市内交通 2.5 元/km 且单段不低于 10 元 |

种子路线的每日景点分布由 `deploy/scripts/gen_route_schedule_seed.py` 生成：按评分取景点后用地理聚类分天、天内最近邻排序，避免"上午故宫下午长城傍晚回市区"这类穿城行程。


### 跨城接驳（出发城市 → 路线城市）

`GET /api/routes/{id}/transfer?fromCityId=` 在用户城市与路线城市不一致时，给出「怎么去」：

| 维度 | 实现 |
|------|------|
| 自驾 | 高德驾车路径规划，返回真实里程与含实时路况的耗时 |
| 公共交通 | 高德公交集成换乘，返回时长与参考票价；取不到时字段为 null + notes 说明 |
| 铁路 | **不内置车次也不做网页抓取**：12306 无公开接口，社区 MCP 依赖网页接口，既有合规风险又会在现场失效；改为拼官方查询深链（出发/到达城市 + 次日日期） |
| 降级 | 城市中心坐标缺失、高德不可用都只写进 `notes`，不编造数字、不阻断整页 |
| 门槛 | 同城路线直接返回 `crossCity=false`，前端不渲染卡片 |

对应前端：路线详情页在四张总览卡下方插入「跨城接驳」卡片，三个指标 + 「查 12306 余票」官方深链。

### 餐厅数据规模（每城 30+ 家）

种子数据每城只有 5-8 家，一按菜系筛就只剩 1 家，看起来像"显示不全"。现在按城市把高德「餐饮服务」POI 补进来：

| 环节 | 实现 |
|------|------|
| 抓取 | `deploy/scripts/import_restaurants_amap.py`：每城 `keywords=美食&types=050000&citylimit=true` 取 3 页共 75 个候选 |
| 采信门槛 | 必须有评分（否则参与不了「再看评分」）且必须有可代理的门店照；营业时间规范成 `HH:MM-HH:MM` |
| 菜系判定 | 品牌 → 店名 → 高德具体 type → 标签 → 通用 type 五层：品牌表挡掉「必胜客→韩国料理」，店名挡掉「好记·新淮扬→粤菜」，通用类目（快餐厅/中餐厅/餐饮相关）不参与判定，最后归一到 25 类词表，认不出落「其他美食」 |
| 取样 | 按菜系分组轮转取 26 家，避免一屏全是火锅店；与已有门店按「去括号主名」去重 |
| 图片 | 优先 `store.is.autonavi.com`（约 35KB），没有再退 `aos-comment.amap.com`（常 1MB+），一页 30 张不会拖成十几秒 |
| 结果 | 483 家、每城 31-34 家；二次访问（图片已进服务端缓存）2.2s |

### 餐厅图片（真实门店照 + 定制示意卡）

改造前 93 家餐厅共用 8 张菜系示意图，同一城市页面会出现 3-5 家店同一张图（长沙三家火锅店全是 `hotpot.jpg`）。现在按「能拿到真实照片就用真实照片，拿不到才用唯一示意卡」处理：

| 环节 | 实现 |
|------|------|
| 真实门店照 | `deploy/scripts/enrich_restaurants_amap.py` 按门店检索高德 POI：type 必须落在餐饮大类，名称按「全名相等 > 互含 > 去括号主名互含」打分，**score < 6 不采用**；77/93 命中 |
| 同图消解 | `refetch_photo.py` 对同一门店的重复记录取同 POI 的第 2 张照片（武汉蔡林记两条记录） |
| 兜底示意卡 | `gen_restaurant_placeholder.py` 生成 1280×720 门店卡片（菜系配色 + 菜系大字 + 门店名 + 城市），16 家各一张，不再共用菜系图 |
| 标注 | 本地图标 `{菜系} · 示意图`，外链门店照标 `门店照片`，不把示意图冒充实拍 |
| 部署 | 卡片随 `deploy/assets/food/` 入库，部署时同步到服务器 `~/travel-media/food/`，由 `GET /attractions/media/local/{name}` 提供 |

## 架构总览

```mermaid
flowchart LR
    Browser[React 19 + Vite] -->|HTTP /api| Gateway[Spring Cloud Gateway :8090]

    Gateway --> User[user-service :8091]
    Gateway --> Attraction[attraction-service :8092]
    Gateway --> Route[route-service :8093]
    Gateway --> Collection[collection-service :8094]
    Gateway --> File[file-service :8095]

    User --> MySQL[(MySQL 8)]
    Attraction --> MySQL
    Route --> MySQL
    Collection --> MySQL
    File --> MySQL

    User --> Redis[(Redis)]
    Attraction --> Redis
    Route --> Redis
    Collection --> Redis
    File --> Redis

    User -.可靠通知.-> Rabbit[(云 RabbitMQ)]
    Rabbit -.消费落库.-> Collection
    Route -.真实路线/路况.-> AMap[高德开放平台]
    Attraction -.地点/天气/设施.-> AMap
    Route -.条件可用.-> Qwen[通义千问]
    Route -.条件可用.-> Baidu[百度 AI]

    Nacos[Nacos：仅本地启动模式] -.注册发现.-> Gateway
    Nacos -.注册发现.-> User
    Nacos -.注册发现.-> Attraction
    Nacos -.注册发现.-> Route
    Nacos -.注册发现.-> Collection
    Nacos -.注册发现.-> File
```

### 运行模块

| 模块 | 端口 | 主要职责 |
|------|------|----------|
| Gateway | 8090 | 路由、JWT 验签、可信用户头重建、入口限流配置 |
| User Service | 8091 | 注册、登录、Token、资料与密码 |
| Attraction Service | 8092 | 城市、景点、点评、高德地点搜索、天气与周边设施 |
| Route Service | 8093 | 路线、日程、优化、高德驾车路况和条件 AI 接口 |
| Collection Service | 8094 | 收藏、评论、游记、分享、通知、反馈和统计 |
| File Service | 8095 | 文件、分类、标签和版本 |
| `common` | 非运行模块 | 实体、Mapper、安全、幂等、Redis、RabbitMQ 和第三方调用基础设施 |

### 两种部署模式

| 模式 | 服务发现 | MySQL/Redis | RabbitMQ | 适用场景 |
|------|----------|-------------|----------|----------|
| Win11 本地脚本 | 内置 Nacos | 本机服务 | 云端 | 当前开发、调试和 JMeter 验收 |
| Docker Compose | 关闭 Nacos，使用容器 DNS 静态路由 | Compose 容器 | 外部云 broker | 一体化容器展示 |

Compose **不包含 Nacos，也不启动本地 RabbitMQ**。

### 线上演示部署（腾讯云轻量）

| 项 | 值 |
|----|----|
| 前端 | `http://100.80.77.105:8097`（nginx → `/var/www/travel`，SPA 回退到 `index.html`） |
| 反向代理 | `/api/` → `127.0.0.1:8090`（Gateway），`proxy_set_header Host $http_host` 保留端口 |
| 上传体积 | nginx 需 `client_max_body_size 12m`，否则手机照片先被 nginx 挡掉（默认 1MB），到不了后端的 10MB 业务上限 |
| CORS | 该地址必须出现在 `travel.env` 的 `CORS_ALLOWED_ORIGINS`：网关按 Origin 与 Host+端口比对是否跨域，**同源 POST 也会被当跨域拦成 403**，只加 Host 头不解决 |
| 端口占用 | 8096 已分给 novel-agent（反代 8083），travel 用 8097；不要再把两者放同一端口 |
| 定位 | 浏览器只在 HTTPS 或 localhost 下允许 geolocation；`http://<公网IP>:端口` 下「使用当前位置」会置灰并提示，属预期行为 |

## 核心工程设计

### 1. 认证与授权

- Gateway 移除客户端伪造的 `X-User-*` 请求头，校验 JWT 后重新注入可信身份。
- 每个业务服务再次解析 Bearer Token、检查 Redis 黑名单并建立 Spring Security 上下文。
- 路线、收藏、评论、文件和用户资料写操作执行角色或对象所有权校验。
- `JWT_SECRET` 为空或不足 32 字节时 Gateway 拒绝启动。

### 2. HTTP 幂等

- 已认证写请求支持 `Idempotency-Key`，前端 Axios 拦截器自动生成并在重试时复用。
- Redis Lua 原子维护 `PROCESSING` / `COMPLETED` 状态，并缓存首次状态码和响应体。
- 同键不同请求返回 409，处理中返回 409，完成请求返回原响应并附带 `Idempotency-Replayed: true`。
- Redis 不可用时返回 503 且不执行写库；关键业务再由 MySQL 唯一键兜底。

### 3. 路线优化一致性

- 同一路线先获取 Redisson 分布式锁，再在事务中使用 `SELECT ... FOR UPDATE` 锁定完整日程。
- 换位先把旧 `visit_order` 写成 `-id`，再批量写回 1..N，避免临时唯一键冲突。
- `uk_route_day_visit_order(route_id, day_number, visit_order)` 保证同一天位置唯一。
- 无变化请求不重复更新、不重复写历史；优化历史在事务提交后写 Redis，缓存失败不回滚 MySQL。
- 当前 `/route-optimization/apply` 使用显式完整顺序或按天最近邻排序；仓库中的 `GeneticAlgorithmTSP` 属于算法实验，不包装成当前入口的线上最优解。

### 4. RabbitMQ 可靠通知

- publisher confirm、mandatory returned、手动 ACK、5/30/120 秒 TTL 重试队列和 DLQ。
- Redis 消费状态机做快速幂等，`notification.source_message_id` 唯一键做最终兜底。
- 重试或死信消息只有获得 broker confirm 且未 returned 后，消费者才 ACK 原消息。
- 消息状态表支持状态记录和补偿抢占原语；当前尚无自动定时补偿扫描任务，不宣称完整 Outbox 自动重投。

### 5. 真实数据原则

- 路线距离、时长和拥堵来自高德驾车 API 的真实响应；失败时返回 `dataAvailable=false`。
- 没有历史客流明细时，历史平均和趋势接口明确不可用，不生成随机曲线。
- 没有可信价格或安全数据时，预算、安全评分和高级攻略接口明确不可用。
- 大模型输出只作为辅助文本，不作为交通、价格、开放时间或安全事实。

四条完整时序图见 [核心链路时序图](backend/docs/showcase/ARCHITECTURE_SEQUENCE_DIAGRAMS.md)。

## 能力边界

### 已验证并适合主演示

- JWT 登录、角色与对象所有权校验。
- 景点/城市/餐厅查询、景点点评原子 UPSERT。
- 路线 CRUD、收藏、评论、分享和路线优化一致性。
- HTTP 幂等响应复用、Redis 故障 fail-closed、数据库唯一键兜底。
- RabbitMQ 可靠消费代码与本地测试、JMeter 并发验证资产。

### 需要外部条件

- 高德地点搜索、天气、周边设施、路线与路况：需要真实 `AMAP_API_KEY`。
- 云 RabbitMQ：需要 broker 地址和凭据，并显式开启可靠通知开关。
- 通义千问文本能力：需要 `QWEN_API_KEY`。
- 图像识别（主路径）：本地图片上传 `POST /ai/image-analysis/upload`，走已有 OpenAI 兼容多模态端点（`AI_API_URL`/`AI_API_KEY`），需要登录；单文件 ≤10MB，按文件头校验 JPEG/PNG/GIF/BMP/WEBP。
- 百度 URL 图像识别：仅作兜底，需要 `BAIDU_*` 和远程图片域名白名单。

### 不可用、遗留或不在范围

- 高级攻略、预算、安全评分和无数据源个性化推荐不作为完成能力。
- 相似景点与多模态推荐/搜索仍是占位实现，已从演示主线排除。
- URL 方式识图（`POST /ai/image-analysis`）保留但需要图片域名白名单，演示走上传入口。
- 不建设 Milvus/RAG、短信计费、订单支付、酒店门票库存和历史客流预测。

逐项状态、降级行为和展示红线见 [项目能力边界](backend/docs/showcase/CAPABILITY_BOUNDARIES.md)。

## 快速开始

### 前置条件

- JDK 21（编译用 `--release 21`；线上运行时同为 openjdk 21）、Maven 3.8+、Node.js 18+
- MySQL 8、Redis 6+
- Windows 本地模式需要项目内置 Nacos
- Docker Compose 模式需要 Docker Desktop，并准备云 RabbitMQ 连接参数

### 方式一：Win11 本地模式（当前推荐）

在当前 PowerShell 会话设置数据库、Redis、JWT 和可选外部服务环境变量。`start-all.bat` 也会读取 `deploy/.env`，但只作为默认值：当前会话已设置的同名变量优先。

```powershell
$env:JWT_SECRET = '<至少 32 字节的本地密钥>'
$env:DB_HOST = '127.0.0.1'
$env:DB_PORT = '3306'
$env:DB_NAME = 'travel_website'
$env:DB_USERNAME = 'root'
$env:DB_PASSWORD = '<本机 MySQL 密码>'
$env:REDIS_HOST = '127.0.0.1'
$env:REDIS_PORT = '6379'
$env:REDIS_PASSWORD = '<本机 Redis 密码>'

.\start-all.bat
npm --prefix frontend install
npm --prefix frontend run dev
```

- 前端：`http://localhost:3000`
- Gateway：`http://localhost:8090`
- Nacos：`http://localhost:8848/nacos`

详细排障步骤见 [STARTUP_GUIDE.md](STARTUP_GUIDE.md)。

### 方式二：Docker Compose

```powershell
Copy-Item deploy\.env.example deploy\.env
# 编辑 deploy/.env，至少修改密码、JWT_SECRET 和云 RabbitMQ 连接参数
docker compose --env-file deploy/.env -f deploy/docker-compose.yml up --build -d
```

- Web：`http://localhost:8080`
- Gateway：`http://localhost:8090`
- Compose 会启动 MySQL、Redis、5 个业务服务、Gateway 和 Web。
- Compose 关闭 Nacos/Sentinel/Seata，并通过容器 DNS 使用静态 Gateway 路由。
- `RABBITMQ_HOST`、账号和密码必须指向外部 broker；可靠通知功能开关默认仍为 `false`。

## 关键环境变量

| 变量 | 用途 | 默认/要求 |
|------|------|-----------|
| `JWT_SECRET` | JWT 签名 | 必填，至少 32 字节 |
| `DB_*` | MySQL | 本地默认 `127.0.0.1:3306/travel_website` |
| `REDIS_*` | Redis、锁、缓存、幂等 | 本地默认 `127.0.0.1:6379` |
| `RABBITMQ_*` | 云 RabbitMQ | 外部验收时必填 |
| `MQ_RELIABLE_NOTIFICATION_*_ENABLED` | 拓扑、生产者、消费者开关 | 默认 `false` |
| `MQ_STATUS_PERSISTENCE_ENABLED` | 消息状态表 | 默认 `false` |
| `AMAP_API_KEY` | 高德 Web 服务 | 地点、天气、设施和真实交通必填 |
| `AMAP_MAX_QPS` | 单实例高德限流 | 默认 `3`，与当前账号 QPS 配额一致 |
| `QWEN_API_KEY` | 通义千问 | 文本 AI 可选 |
| `BAIDU_*` | 百度 AI | 图像识别可选 |
| `CAPTCHA_DEMO_MODE` | 本地验证码展示 | 默认 `false`，公开环境禁止开启 |

模板见 [deploy/.env.example](deploy/.env.example)。

## API 示例

统一入口为 `http://localhost:8090/api/**`，响应使用 `Result<T>`。

```powershell
$baseUrl = 'http://127.0.0.1:8090/api'

# 公开景点查询
Invoke-RestMethod "$baseUrl/attractions"

# 登录
$login = Invoke-RestMethod -Method Post `
  -Uri "$baseUrl/users/login" `
  -ContentType 'application/json' `
  -Body (@{ username = '<账号>'; password = '<密码>' } | ConvertTo-Json)

$headers = @{ Authorization = "Bearer $($login.data.token)" }
Invoke-RestMethod -Headers $headers "$baseUrl/routes/my"
```

幂等重放、路线优化、高德和 RabbitMQ 的完整演示命令见 [五分钟演示脚本](backend/docs/showcase/DEMO_SCRIPT_5_MINUTES.md)。

## 验证与压测

```powershell
# 后端全量测试
.\mvnw.cmd -q -f backend\pom.xml clean test

# 前端静态检查与构建
npm --prefix frontend run lint
npm --prefix frontend run build

# 100 并发场景
.\ops\jmeter\run-idempotency-test.ps1 -Threads 100
.\ops\jmeter\run-attraction-review-upsert-test.ps1 -Threads 100
.\ops\jmeter\run-route-comment-like-test.ps1 -Threads 100
.\ops\jmeter\run-route-optimization-test.ps1 -Threads 100
```

JMeter 使用和指标解释见 [JMETER_IDEMPOTENCY_TEST.md](backend/docs/performance/JMETER_IDEMPOTENCY_TEST.md)。

## 项目结构

```text
travel/
├── backend/                 # Maven 多模块后端
│   ├── common/
│   ├── gateway/
│   ├── user-service/
│   ├── attraction-service/
│   ├── route-service/
│   ├── collection-service/
│   ├── file-service/
│   └── docs/
├── frontend/                # React 19 + TypeScript + Vite
├── deploy/                  # Docker Compose、Dockerfile、Nginx、环境变量模板
├── ops/                     # JMeter、高德、RabbitMQ 与运维脚本
├── run-logs/                # 本地验收证据（运行时生成）
├── start-all.bat
└── STARTUP_GUIDE.md
```

## 展示文档

- [核心链路时序图](backend/docs/showcase/ARCHITECTURE_SEQUENCE_DIAGRAMS.md)
- [项目能力边界](backend/docs/showcase/CAPABILITY_BOUNDARIES.md)
- [五分钟演示脚本](backend/docs/showcase/DEMO_SCRIPT_5_MINUTES.md)
- [验收证据索引](backend/docs/showcase/EVIDENCE_INDEX.md)
- [业务与工程治理计划](backend/docs/PROJECT_HARDENING_PLAN.md)
- [RabbitMQ 云端配置](backend/docs/infrastructure/RABBITMQ_CLOUD_CONFIGURATION.md)
- [后端说明](backend/README.md)
- [前端说明](frontend/README.md)

## 设计决策

- **幂等性**：为什么要同时使用入口状态机、业务锁和数据库唯一键。
- **并发一致性**：分布式锁、行锁、事务边界和唯一约束如何协作。
- **消息可靠性**：confirm、returned、manual ACK、TTL 重试、DLQ 与消费幂等。
- **外部依赖治理**：超时、响应体上限、并发舱壁、Key 脱敏和明确降级。
- **数据可信度**：没有数据源时为何返回不可用，而不是生成漂亮但不可验证的数据。
- **工程验证**：单元测试、真实服务集成、JMeter 指标和数据库最终状态如何形成证据链。

## 演进路线（P2 取舍）

以下项为已评估、当前阶段刻意不实施的演进方向，记录取舍依据。

### 路线规划引擎 P2：街道级路网与热点城市预置（**南京已上线**，多城数据包待扩）

当前路线规划为三层混合架构：遗传算法（贪心最近邻种子 + 早停 + 2-opt 开放路径修正）坐标粗排 → 高德真实路网精排。算法参数与分流阈值由 **2640 组暴力基准实验**支撑（代码与数据 `experiments/travel-algo-lab/`）：

| 结论 | 数据 |
|---|---|
| 参数不敏感（混合局部搜索兜底质量） | 满血网格 576 组合×3 种子，Top10 结果跨度仅 0.6%；FAST 档仅劣化 0.45% |
| GA 质量优势上限 n≈400 | n=400：GA +10.3% vs NN+2-opt +6.2%；n=6400/12800：GA 被时限截断且质量被反超 |
| 大规模正解 = 贪心最近邻 + 2-opt(k=10) | n=3200 2.1s、n=12800 24.7s（均无截断） |
| 分层聚类当前实现不合格 | 簇间拼接破坏空间相邻性，质量 -8%~-15%，留作实验项 |

生产分流（`GaPreset.forScale` + `GA_MAX_N=400`）：≤8 FAST / 9-400 STANDARD·QUALITY / >400 NN+2-opt 快速路径。

街道级（单城 POI 万级）演进方案：
- **分层规划**：候选圈人（Redis GEO / H3 六边形分桶）→ 当日候选 20-30 个粗排（现有 GA + 路网近似距离）→ 精排仅当日链相邻段查真路网（缓存命中目标 ≥90%，未命中才打高德）——粗排序用坐标近似，精排用真路网，两层误差由实验验证可控
- **热点城市数据包预置**：Top N 热点城市离线建包——OSM 抽取路网 + GraphHopper CH 预处理（城内任意两点毫秒级查询）；城内 Top 1000 POI 两两真路网距离预热 Redis（约 20MB/城）；H3 索引与景点元数据（营业时间/票价/建议时长）随包固化；冷城按需构建 + LRU 淘汰
- **失效分层**：路网拓扑周级版本化重建；真路网距离缓存天级 TTL；实时路况/限行不进缓存仅精排段实时查；票价/营业时间事件驱动失效——按变化速度分层是缓存体系设计的通用原则
- **规模目标**：单城规划 P95 < 1s（当前依赖高德 API RTT 串行 ~5s，需并行化 + 缓存命中率保障）
- 触发条件：接入单城街道级 POI 数据源时实施；GraphHopper 为 Java 生态内嵌选型（不起外部服务）

**当前进度（2026-12-08）**：路网已**在线上生效**——`RoadNetworkService`（OSM 导入 + CH 预处理 + 诚实降级）+
`RoadDistanceCache`（11m 网格键 + 无向规范化 + 天级 TTL + LRU 200k），缺数据时自动降级坐标近似、
不影响启动与 CI。真数据实测与接入计划见 [`docs/ROADNET_PILOT.md`](docs/ROADNET_PILOT.md)。

上线过程里踩到两个真问题，都修了：

| 问题 | 现象 | 处理 |
|------|------|------|
| GraphHopper 9.1 与 Jackson 2.19+ 不兼容 | 配了 `osm-path` 仍然全程降级：导入写 properties 时 `NoSuchFieldError: SNAKE_CASE` | GH 的 `EncodedValueSerializer` 用了 jackson 2.19 已移除的 `PropertyNamingStrategy.SNAKE_CASE`；只把 route-service 的 jackson 钉在 2.18.2（GH 10 需 JDK21） |
| 导入峰值内存挤压同机服务 | 服务器可用 1.7G，而 6 个服务已占 5.6G | 导入放到开发机（`deploy/scripts/roadnet/ImportRoadnet.java`，南京 4 秒 / 堆峰值 252MB），只把 7MB 图缓存上传；线上 `-Xmx420m`、`MemoryMax=800M` 只负责加载 |

现状：南京路线的段距来源为 `ROAD_NETWORK`（例：明孝陵→中山陵 3.52 km），非覆盖城市（如北京）继续标
`HAVERSINE` 并在 notes 说明；一段在图内一段在图外时报 `MIXED`，不再因为一段降级就把整条路线标成估算。

### 按服务分库（当前：五服务共库 23 表）
- 结论：真分库改造（A/B 表归属、跨库查询改写、分布式事务）成本高，业务量不需要，仅保留方案文档。
- 过渡路径：schema 级分离（每服务独立 schema、独立账号授权）→ 按服务归属拆表：user 库（users/user_auth）、attraction 库（attractions/attraction_cache）、route 库（routes/route_shares/ai_conversations）、collection 库（collections/notes/notifications）；跨服务查询走 API 而非 JOIN；全局唯一 ID 已有负 id 换位与状态机基础。
- 触发条件：单表数据量进入千万级或写入 QPS 成为瓶颈时再实施。

### SkyWalking 全链路追踪（当前：MDC traceId 日志串联）
- 结论：2C8G 单机上 SkyWalking agent + OAP 常驻开销约 10-15% 内存，演示项目不装。
- 现有替代：Gateway TraceIdGlobalFilter + 服务端 TraceIdFilter + MQ 消息头携带，一个 traceId 从网关串到 MQ 消费端；配合 Prometheus/Grafana 已覆盖 QPS/P95/JVM/GC/5xx。
- 触发条件：服务数或流量上量、日志串联排查不够用时再引入 APM（可选 OTel 生态而非绑定 SkyWalking）。

### JWT 轮换（kid + 多密钥池）
- 结论：单实例演示场景收益低，当前为固定 JWT_SECRET（≥32 字节强校验）。
- 方案：密钥池 + kid 声明，签发用最新密钥、验证按 kid 匹配历史密钥，重叠窗口期平滑轮换；Gateway 与 common 共享同一 Key 工厂（契约测试已固化）。
- 触发条件：多实例长期运行、需要密钥泄露应急能力时实施。

### 其余明确不做
- Seata：无 @GlobalTransactional 场景，启用是空转；保持"预留 + 最终一致性"设计。
- K8s / 微前端 / SSR：成本与当前阶段不匹配。

## License

[Apache License 2.0](LICENSE)
