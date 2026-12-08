package travel.common.utils;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;

/**
 * 高德地图服务类
 */
@Slf4j
@Service
public class AMapService {

    private static final Pattern API_KEY_QUERY_PATTERN =
            Pattern.compile("(?i)([?&]key=)[^&\\s]+");

    @Value("${amap.api-key}")
    private String apiKey;

    @Value("${amap.api-url:https://restapi.amap.com/v3}")
    private String apiUrl;

    @Value("${travel.external.max-response-bytes:1048576}")
    private long maxResponseBytes = 1_048_576L;

    private final OkHttpClient httpClient;
    private final ObjectMapper objectMapper;
    private final AICacheManager cacheManager;
    private final ExternalCallBulkheadRegistry bulkheadRegistry;
    private final ExternalCallRateLimiter rateLimiter;

    @Autowired
    public AMapService(AICacheManager cacheManager,
                       ExternalCallBulkheadRegistry bulkheadRegistry,
                       @Value("${travel.external.amap.max-qps:3}") int maxQps,
                       @Value("${travel.external.amap.rate-limit-max-wait-ms:1000}") long maxWaitMillis) {
        this(cacheManager, bulkheadRegistry, new ExternalCallRateLimiter(maxQps, maxWaitMillis));
    }

    public AMapService(AICacheManager cacheManager, ExternalCallBulkheadRegistry bulkheadRegistry) {
        this(cacheManager, bulkheadRegistry, new ExternalCallRateLimiter(3, 1000));
    }

    AMapService(AICacheManager cacheManager, ExternalCallBulkheadRegistry bulkheadRegistry,
                ExternalCallRateLimiter rateLimiter) {
        this.httpClient = new OkHttpClient.Builder()
                .connectTimeout(10, TimeUnit.SECONDS)
                .readTimeout(10, TimeUnit.SECONDS)
                .callTimeout(15, TimeUnit.SECONDS)
                .build();
        this.objectMapper = new ObjectMapper();
        this.cacheManager = cacheManager;
        this.bulkheadRegistry = bulkheadRegistry;
        this.rateLimiter = rateLimiter;
    }

    /**
     * 获取天气信息（通过城市编码）- 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> getWeather(String cityCode) {
        return (Map<String, Object>) cacheManager.getOrSetWeatherCache(cityCode, () -> {
            try {
                String url = String.format("%s/weather/weatherInfo?city=%s&key=%s&extensions=base",
                        apiUrl, cityCode, apiKey);

                Request request = new Request.Builder()
                        .url(url)
                        .get()
                        .build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);

                        if ("1".equals(jsonNode.get("status").asText())) {
                            JsonNode lives = jsonNode.get("lives").get(0);
                            Map<String, Object> weather = new HashMap<>();
                            weather.put("city", lives.get("city").asText());
                            weather.put("weather", lives.get("weather").asText());
                            weather.put("temperature", lives.get("temperature").asInt());
                            weather.put("winddirection", lives.get("winddirection").asText());
                            weather.put("windpower", lives.get("windpower").asText());
                            weather.put("humidity", lives.get("humidity").asText());
                            log.info("从高德API获取天气成功: cityCode={}", cityCode);
                            return weather;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("获取天气信息失败: {}", sanitizeExceptionMessage(e), e);
            }
            return null;
        });
    }

    /**
     * 获取未来天气预报（extensions=all，高德返回 4 天） - 带缓存。
     *
     * <p>与 {@link #getWeather(String)} 的区别：后者只返回实况，行程规划需要的是
     * 逐日预报（白天气候、气温区间、风向风力），因此单独走一个缓存键（forecast: 前缀）。
     *
     * @param city 城市名或 adcode
     * @return 预报列表，每项含 date/week/dayWeather/nightWeather/dayTemp/nightTemp/dayWind/dayPower；失败返回空列表
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getWeatherForecast(String city) {
        Object cached = cacheManager.getOrSetWeatherCache("forecast:" + city, () -> {
            try {
                String url = String.format("%s/weather/weatherInfo?city=%s&key=%s&extensions=all",
                        apiUrl, java.net.URLEncoder.encode(city, java.nio.charset.StandardCharsets.UTF_8), apiKey);

                Request request = new Request.Builder().url(url).get().build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);
                        if ("1".equals(jsonNode.path("status").asText())) {
                            List<Map<String, Object>> casts = new ArrayList<>();
                            for (JsonNode forecast : jsonNode.path("forecasts")) {
                                for (JsonNode cast : forecast.path("casts")) {
                                    Map<String, Object> item = new HashMap<>();
                                    item.put("date", cast.path("date").asText());
                                    item.put("week", cast.path("week").asText());
                                    item.put("dayWeather", cast.path("dayweather").asText());
                                    item.put("nightWeather", cast.path("nightweather").asText());
                                    item.put("dayTemp", cast.path("daytemp").asInt());
                                    item.put("nightTemp", cast.path("nighttemp").asInt());
                                    item.put("dayWind", cast.path("daywind").asText());
                                    item.put("dayPower", cast.path("daypower").asText());
                                    casts.add(item);
                                }
                            }
                            log.info("从高德API获取天气预报成功: city={}, days={}", city, casts.size());
                            return casts;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("获取天气预报失败: {}", sanitizeExceptionMessage(e), e);
            }
            return List.of();
        });
        return cached instanceof List<?> list ? (List<Map<String, Object>>) list : List.of();
    }

    /**
     * 根据经纬度获取天气信息 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> getWeatherByLocation(String location) {
        try {
            // 先通过逆地理编码获取城市编码（带缓存）
            String[] coords = location.split(",");
            double lng = Double.parseDouble(coords[0]);
            double lat = Double.parseDouble(coords[1]);

            Map<String, Object> geoResult = reverseGeocode(lng, lat);
            if (geoResult != null) {
                Object addressRaw = geoResult.get("addressComponent");
                if (addressRaw instanceof Map<?, ?> addressComponent
                        && addressComponent.get("adcode") != null) {
                    String adcode = addressComponent.get("adcode").toString();
                    return getWeather(adcode);
                }
            }
        } catch (Exception e) {
            log.error("根据位置获取天气失败: {}", sanitizeExceptionMessage(e), e);
        }
        return null;
    }

    /**
     * 驾车路径规划 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> drivingRoute(double originLng, double originLat,
                                            double destLng, double destLat) {
        return (Map<String, Object>) cacheManager.getOrSetRouteCache(
                originLng, originLat, destLng, destLat, "driving_v2", () -> {
                    try {
                        if (apiKey == null || apiKey.isBlank()) {
                            log.error("高德 API Key 未配置，无法获取驾车路线");
                            return null;
                        }
                        String url = String.format(
                                "%s/direction/driving?origin=%f,%f&destination=%f,%f&extensions=all&strategy=0&key=%s",
                                apiUrl, originLng, originLat, destLng, destLat, apiKey);

                        Request request = new Request.Builder()
                                .url(url)
                                .get()
                                .build();

                        rateLimiter.acquire();
                        try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                             Response response = httpClient.newCall(request).execute()) {
                            if (response.isSuccessful() && response.body() != null) {
                                String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                                JsonNode jsonNode = objectMapper.readTree(responseBody);

                                JsonNode paths = jsonNode.path("route").path("paths");
                                if ("1".equals(jsonNode.path("status").asText())
                                        && paths.isArray() && !paths.isEmpty()) {
                                    JsonNode route = paths.get(0);
                                    Map<String, Object> result = new HashMap<>();
                                    result.put("dataAvailable", true);
                                    result.put("source", "amap");
                                    result.put("distance", route.path("distance").asInt());
                                    result.put("duration", route.path("duration").asInt());
                                    result.put("trafficLights", route.path("traffic_lights").asInt());
                                    result.put("steps", route.path("steps"));
                                    log.info("从高德API获取驾车路线成功");
                                    return result;
                                }
                                log.warn("高德驾车路线响应无有效路径: info={}",
                                        jsonNode.path("info").asText("unknown"));
                            }
                        }
                    } catch (IOException | RuntimeException e) {
                        log.error("驾车路径规划失败: {}", sanitizeExceptionMessage(e), e);
                    }
                    return null;
                });
    }

    /**
     * 步行路径规划 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> walkingRoute(double originLng, double originLat,
                                            double destLng, double destLat) {
        return (Map<String, Object>) cacheManager.getOrSetRouteCache(
                originLng, originLat, destLng, destLat, "walking", () -> {
                    try {
                        String url = String.format("%s/direction/walking?origin=%f,%f&destination=%f,%f&key=%s",
                                apiUrl, originLng, originLat, destLng, destLat, apiKey);

                        Request request = new Request.Builder()
                                .url(url)
                                .get()
                                .build();

                        rateLimiter.acquire();
                        try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                             Response response = httpClient.newCall(request).execute()) {
                            if (response.isSuccessful() && response.body() != null) {
                                String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                                JsonNode jsonNode = objectMapper.readTree(responseBody);

                                if ("1".equals(jsonNode.get("status").asText())) {
                                    JsonNode route = jsonNode.get("route").get("paths").get(0);
                                    Map<String, Object> result = new HashMap<>();
                                    result.put("distance", route.get("distance").asInt());
                                    result.put("duration", route.get("duration").asInt());
                                    result.put("steps", route.get("steps"));
                                    log.info("从高德API获取步行路线成功");
                                    return result;
                                }
                            }
                        }
                    } catch (IOException | RuntimeException e) {
                        log.error("步行路径规划失败: {}", sanitizeExceptionMessage(e), e);
                    }
                    return null;
                });
    }

    /**
     * 公共交通路径规划 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> transitRoute(double originLng, double originLat,
                                            double destLng, double destLat, String city) {
        return (Map<String, Object>) cacheManager.getOrSetRouteCache(
                originLng, originLat, destLng, destLat, "transit_" + city, () -> {
                    try {
                        String url = String.format("%s/direction/transit/integrated?origin=%f,%f&destination=%f,%f&city=%s&key=%s",
                                apiUrl, originLng, originLat, destLng, destLat, encode(city), apiKey);

                        Request request = new Request.Builder()
                                .url(url)
                                .get()
                                .build();

                        rateLimiter.acquire();
                        try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                             Response response = httpClient.newCall(request).execute()) {
                            if (response.isSuccessful() && response.body() != null) {
                                String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                                JsonNode jsonNode = objectMapper.readTree(responseBody);

                                if ("1".equals(jsonNode.get("status").asText())) {
                                    JsonNode route = jsonNode.get("route").get("transits").get(0);
                                    Map<String, Object> result = new HashMap<>();
                                    result.put("distance", route.get("distance").asInt());
                                    result.put("duration", route.get("duration").asInt());
                                    result.put("cost", route.get("cost").asText());
                                    log.info("从高德API获取公交路线成功");
                                    return result;
                                }
                            }
                        }
                    } catch (IOException | RuntimeException e) {
                        log.error("公共交通路径规划失败: {}", sanitizeExceptionMessage(e), e);
                    }
                    return null;
                });
    }

    /**
     * 地点搜索 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> searchPlaces(String keywords, String city, int page) {
        return (Map<String, Object>) cacheManager.getOrSetPlaceCache(keywords, city, page, () -> {
            try {
                if (apiKey == null || apiKey.isBlank()) {
                    log.error("高德 API Key 未配置，无法搜索地点");
                    return null;
                }
                String url = String.format("%s/place/text?keywords=%s&city=%s&page=%d&offset=20&extensions=all&key=%s",
                        apiUrl, encode(keywords), encode(city), page, apiKey);

                Request request = new Request.Builder()
                        .url(url)
                        .get()
                        .build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);

                        if ("1".equals(jsonNode.get("status").asText())) {
                            Map<String, Object> result = new HashMap<>();
                            result.put("count", jsonNode.get("count").asInt());
                            result.put("pois", jsonNode.get("pois"));
                            log.info("从高德API搜索地点成功: keywords={}, city={}", keywords, city);
                            return result;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("地点搜索失败: {}", sanitizeExceptionMessage(e), e);
            }
            return null;
        });
    }

    /**
     * 获取实时交通状况 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> getTrafficStatus(String cityCode) {
        return (Map<String, Object>) cacheManager.getOrSetTrafficCache(cityCode, () -> {
            try {
                String url = String.format("%s/traffic/status/road?city=%s&key=%s",
                        apiUrl, cityCode, apiKey);

                Request request = new Request.Builder()
                        .url(url)
                        .get()
                        .build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);

                        if ("1".equals(jsonNode.get("status").asText())) {
                            Map<String, Object> result = new HashMap<>();
                            result.put("trafficinfo", jsonNode.get("trafficinfo"));
                            log.info("从高德API获取交通状况成功: cityCode={}", cityCode);
                            return result;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("获取交通状况失败: {}", sanitizeExceptionMessage(e), e);
            }
            return null;
        });
    }

    /**
     * 逆地理编码（经纬度转地址）- 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> reverseGeocode(double longitude, double latitude) {
        String locationKey = String.format("%.6f,%.6f", longitude, latitude);
        return (Map<String, Object>) cacheManager.getOrSetPlaceCache(locationKey, "geo", 1, () -> {
            try {
                String url = String.format("%s/geocode/regeo?location=%f,%f&key=%s&extensions=base",
                        apiUrl, longitude, latitude, apiKey);

                Request request = new Request.Builder()
                        .url(url)
                        .get()
                        .build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);

                        if ("1".equals(jsonNode.get("status").asText())) {
                            JsonNode regeocode = jsonNode.get("regeocode");
                            // 高德该接口返回下划线命名（formatted_address），此前按驼峰取导致 NPE；
                            // 两种都兼容，避免接口版本差异再次打空。
                            String formatted = textOf(regeocode, "formatted_address", "formattedAddress");
                            Map<String, Object> result = new HashMap<>();
                            result.put("formattedAddress", formatted == null ? "" : formatted);
                            result.put("addressComponent", regeocode.get("addressComponent"));
                            log.info("从高德API逆地理编码成功");
                            return result;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("逆地理编码失败: {}", sanitizeExceptionMessage(e), e);
            }
            return null;
        });
    }

    /**
     * 获取景点周边设施 - 带缓存
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> getNearbyPlaces(double longitude, double latitude,
                                               String types, int radius) {
        String locationKey = String.format("%.6f,%.6f_%s_%d", longitude, latitude, types, radius);
        return (Map<String, Object>) cacheManager.getOrSetPlaceCache(locationKey, "nearby", 1, () -> {
            try {
                if (apiKey == null || apiKey.isBlank()) {
                    log.error("高德 API Key 未配置，无法查询周边设施");
                    return null;
                }
                String url = String.format("%s/place/around?location=%f,%f&types=%s&radius=%d&offset=20&sortrule=distance&key=%s",
                        apiUrl, longitude, latitude, encode(types), radius, apiKey);

                Request request = new Request.Builder()
                        .url(url)
                        .get()
                        .build();

                rateLimiter.acquire();
                try (ExternalCallBulkhead.Permit ignored = bulkheadRegistry.get(ExternalCallBulkheadRegistry.AMAP).acquire();
                     Response response = httpClient.newCall(request).execute()) {
                    if (response.isSuccessful() && response.body() != null) {
                        String responseBody = BoundedHttpBodyReader.readUtf8(response.body(), maxResponseBytes);
                        JsonNode jsonNode = objectMapper.readTree(responseBody);

                        if ("1".equals(jsonNode.get("status").asText())) {
                            Map<String, Object> result = new HashMap<>();
                            result.put("count", jsonNode.get("count").asInt());
                            result.put("pois", jsonNode.get("pois"));
                            log.info("从高德API获取周边设施成功");
                            return result;
                        }
                    }
                }
            } catch (IOException | RuntimeException e) {
                log.error("获取周边设施失败: {}", sanitizeExceptionMessage(e), e);
            }
            return null;
        });
    }

    /** 依次尝试多个字段名，返回第一个非空文本（高德接口存在驼峰/下划线混用）。 */
    private static String textOf(JsonNode node, String... keys) {
        if (node == null) {
            return null;
        }
        for (String key : keys) {
            JsonNode value = node.get(key);
            if (value != null && !value.isNull()) {
                String text = value.asText();
                if (text != null && !text.isBlank()) {
                    return text;
                }
            }
        }
        return null;
    }

    private String sanitizeExceptionMessage(Exception exception) {
        String message = exception.getMessage();
        if (message == null || message.isBlank()) {
            return exception.getClass().getSimpleName();
        }
        if (apiKey != null && !apiKey.isBlank()) {
            message = message.replace(apiKey, "***");
        }
        return API_KEY_QUERY_PATTERN.matcher(message).replaceAll("$1***");
    }

    private String encode(String value) {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8);
    }
}
