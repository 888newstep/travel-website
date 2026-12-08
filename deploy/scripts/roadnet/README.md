# 路网上线操作说明（南京试点）

目标：让 `route-service` 的段间距离从「坐标直线估算」换成真实路网最短距离。
数据不进仓库（OSM 与图缓存都太大），步骤分两段：**开发机导入 → 服务器只加载**。

## 为什么导入要在开发机做

服务器 7.7G 内存已被 6 个服务和 milvus 占掉 5.6G，GraphHopper 首导峰值要 1G+，
直接在生产导入会把同机服务挤到 swap。图缓存只是从磁盘加载进堆，峰值低一档，
所以导入放开发机，服务器只负责加载。

## 一、开发机生成图缓存

```bash
cd backend/route-service
mvn -q -pl route-service -Dmaven.repo.local="C:\Users\xiaohongfu\.m2\repository" \
    dependency:build-classpath -Dmdep.outputFile=cp.txt

# javac/java 参数写进 argfile，Windows 命令行有长度上限
# （cp.txt 32KB，直接拼进命令行会报 Argument list too long）
javac @javac.args   # 内容见下
java  @java.args    # 内容见下
```

`javac.args` 形如：

```
-encoding UTF-8
-cp "target/classes;<cp.txt 内容>"
-d <编译输出目录>
"deploy/scripts/roadnet/ImportRoadnet.java"
```

`java.args` 形如：

```
-Xmx1600m
-cp "<编译输出目录>;target/classes;target/classes;<cp.txt 内容>"
ImportRoadnet
"E:/dev-cache/osm/nanjing_core.osm"
"E:/dev-cache/osm/graph-cache-nanjing2"
```

实测：南京城区 + 禄口机场（17,237 节点 / 24,206 条边）导入 4 秒，堆峰值 252MB，
产出图缓存 7.1MB。

> 注意：**classpath 里必须让 jackson 2.18.x 排在前面**（或直接把 route-service 的
> jackson 钉在 2.18.2，pom 里已这么处理）。GraphHopper 9.1 的
> `EncodedValueSerializer` 用了 jackson 2.19 已移除的
> `PropertyNamingStrategy.SNAKE_CASE`，版本不对会在导入最后一步写 properties 时
> 抛 `NoSuchFieldError`，表现为「配了路网却仍然全程降级」。

## 二、服务器加载

```bash
# 1. 上传数据与图缓存
scp -r graph-cache-nanjing2 nanjing_core.osm ubuntu@HOST:/home/ubuntu/travel/roadnet/

# 2. 加 systemd drop-in（不动原 unit，删掉这个文件即可回滚）
sudo tee /etc/systemd/system/travel-route.service.d/roadnet.conf >/dev/null <<'EOF'
[Service]
Environment="TRAVEL_ROADNET_OSM_PATH=/home/ubuntu/travel/roadnet/nanjing_core.osm"
Environment="TRAVEL_ROADNET_GRAPH_CACHE=/home/ubuntu/travel/roadnet/graph-cache-nanjing2"
ExecStart=
ExecStart=/usr/bin/java -Xms128m -Xmx420m -XX:MaxMetaspaceSize=180m -jar /home/ubuntu/travel/route.jar --server.port=8093 --spring.config.additional-location=file:/home/ubuntu/travel/config/application-cloud.yml
MemoryMax=800M
EOF

sudo systemctl daemon-reload
sudo systemctl restart travel-route.service
```

## 三、验收

```bash
# 南京路线应报 ROAD_NETWORK
curl -s localhost:8090/api/routes/12/plan | jq '.data.distanceSource'

# 非覆盖城市应报 HAVERSINE 并在 notes 里说明
curl -s localhost:8090/api/routes/1/plan  | jq '.data.distanceSource, .data.notes'

# 启动日志里应有：路网服务就绪: osm=..., 节点数=17237
journalctl -u travel-route.service --since "5 min ago" | grep 路网
```

三种来源语义：`ROAD_NETWORK` 全部走图、`MIXED` 部分站点在图外、`HAVERSINE` 全部估算。

## 四、扩城

`RoadNetworkService` 是「一个实例一张图」，多城要换数据包（或改成按城市路由的多图实例）。
换城市只需替换 PBF/图缓存路径，代码不用动；未覆盖城市自动降级，不会影响其它城市。
