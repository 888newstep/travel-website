package travel.attraction.service.support;

import jakarta.annotation.PreDestroy;
import lombok.extern.slf4j.Slf4j;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.Arrays;
import java.util.Locale;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

/**
 * 外链图片的服务端代理与本地缓存。
 *
 * <p>为什么需要：种子数据的图片全部指向 picsum.photos，它 302 跳到 fastly 海外节点，
 * 国内实测单张 1.0-1.2s（含一次 TLS 握手 + 一次重定向），一屏 20 张就是十几秒。
 * 浏览器每次刷新都要重新握手，观感就是"图片加载慢"。
 *
 * <p>做法：第一次请求由服务端拉取并落盘（{@code travel.media.cache-dir}），之后直接从本地
 * 返回，配合 {@code Cache-Control: immutable} 让浏览器也长期缓存。第二次起是本机磁盘读，
 * 亚毫秒级。
 *
 * <p>安全约束：只允许 http/https 且 host 命中白名单（默认只放 picsum 的两个域名），
 * 防止这个接口被当成 SSRF 跳板；下载体积上限、超时、失败不写盘（避免缓存住一次抖动）。
 */
@Slf4j
@Service
public class MediaCacheService {

    private static final long MAX_BYTES = 8L * 1024 * 1024;

    private final Path cacheDir;
    private final Set<String> allowedHosts;
    private final OkHttpClient httpClient;
    /** 单飞：同一 URL 并发请求只下载一次，其余等同一个结果 */
    private final ConcurrentHashMap<String, Object> inFlight = new ConcurrentHashMap<>();

    public MediaCacheService(@Value("${travel.media.cache-dir:${user.home}/travel-media}") String cacheDir,
                             @Value("${travel.media.allowed-hosts:picsum.photos,fastly.picsum.photos,images.unsplash.com,store.is.autonavi.com,aos-comment.amap.com}")
                             String allowedHosts) {
        this.cacheDir = Paths.get(cacheDir).toAbsolutePath().normalize();
        this.allowedHosts = Arrays.stream(allowedHosts.split(","))
                .map(String::trim)
                .filter(item -> !item.isEmpty())
                .map(item -> item.toLowerCase(Locale.ROOT))
                .collect(Collectors.toUnmodifiableSet());
        this.httpClient = new OkHttpClient.Builder()
                .connectTimeout(Duration.ofSeconds(8))
                .readTimeout(Duration.ofSeconds(15))
                .followRedirects(true)
                .build();
        try {
            Files.createDirectories(this.cacheDir);
        } catch (IOException exception) {
            log.warn("创建图片缓存目录失败: {}, error={}", this.cacheDir, exception.getMessage());
        }
        log.info("图片代理缓存已启用: dir={}, allowedHosts={}", this.cacheDir, this.allowedHosts);
    }

    /** 本地文件名白名单：只允许小写字母、数字、连字符与常见图片扩展名，杜绝目录穿越。 */
    private static final java.util.regex.Pattern SAFE_NAME =
            java.util.regex.Pattern.compile("^[a-z0-9][a-z0-9_-]{0,63}\\.(jpg|jpeg|png|webp|gif)$");

    /**
     * 读取随服务一起部署的本地图片（如各菜系示意图）。
     *
     * @param name 文件名，必须命中 {@link #SAFE_NAME}
     * @return 读不到或名字非法时返回 null
     */
    public MediaPayload readLocal(String name) {
        if (name == null || !SAFE_NAME.matcher(name).matches()) {
            log.warn("拒绝非法的本地图片名: {}", name);
            return null;
        }
        Path path = cacheDir.resolve("food").resolve(name).normalize();
        if (!path.startsWith(cacheDir)) {
            return null;
        }
        if (!Files.isRegularFile(path)) {
            return null;
        }
        try {
            byte[] body = Files.readAllBytes(path);
            return new MediaPayload(body, contentTypeOf(path), quote(sha256("local:" + name)), true);
        } catch (IOException exception) {
            log.warn("读取本地图片失败: name={}, error={}", name, exception.getMessage());
            return null;
        }
    }

    /** 代理结果：内容 + 类型 + ETag + 是否命中本地缓存。 */
    public record MediaPayload(byte[] body, String contentType, String etag, boolean cacheHit) {
    }

    /** URL 是否在允许范围内（协议 + host 白名单）。 */
    public boolean isAllowed(String url) {
        if (url == null || url.isBlank()) {
            return false;
        }
        String lower = url.trim().toLowerCase(Locale.ROOT);
        if (!lower.startsWith("http://") && !lower.startsWith("https://")) {
            return false;
        }
        String host = hostOf(lower);
        return host != null && allowedHosts.contains(host);
    }

    private String hostOf(String url) {
        try {
            return java.net.URI.create(url).getHost();
        } catch (IllegalArgumentException exception) {
            return null;
        }
    }

    /**
     * 取图片：命中本地缓存直接返回，否则下载后落盘。
     *
     * @return 取不到（非白名单 / 下载失败 / 超过体积上限）时返回 null，由调用方决定降级
     */
    public MediaPayload fetch(String url) {
        if (!isAllowed(url)) {
            return null;
        }
        String normalized = url.trim();
        String key = sha256(normalized);
        Path target = cacheDir.resolve(key + guessExtension(normalized));

        if (Files.isRegularFile(target)) {
            try {
                return new MediaPayload(Files.readAllBytes(target), contentTypeOf(target), quote(key), true);
            } catch (IOException exception) {
                log.warn("读取图片缓存失败，转为重新下载: {}", exception.getMessage());
            }
        }

        Object lock = inFlight.computeIfAbsent(key, ignored -> new Object());
        try {
            synchronized (lock) {
                if (Files.isRegularFile(target)) {
                    return new MediaPayload(Files.readAllBytes(target), contentTypeOf(target), quote(key), true);
                }
                return download(normalized, key, target);
            }
        } catch (IOException exception) {
            log.warn("图片代理失败: url={}, error={}", normalized, exception.getMessage());
            return null;
        } finally {
            inFlight.remove(key);
        }
    }

    private MediaPayload download(String url, String key, Path target) throws IOException {
        Request request = new Request.Builder().url(url).get().build();
        try (Response response = httpClient.newCall(request).execute()) {
            if (!response.isSuccessful() || response.body() == null) {
                log.warn("图片源返回异常: url={}, code={}", url, response.code());
                return null;
            }
            long declared = response.body().contentLength();
            if (declared > MAX_BYTES) {
                log.warn("图片超过体积上限: url={}, size={}", url, declared);
                return null;
            }
            byte[] bytes = response.body().bytes();
            if (bytes.length == 0 || bytes.length > MAX_BYTES) {
                return null;
            }
            String contentType = response.header("Content-Type", "image/jpeg");
            // 先写临时文件再原子移动，避免半个文件被后续请求当成有效缓存
            Path tmp = Files.createTempFile(cacheDir, key, ".tmp");
            Files.write(tmp, bytes);
            Files.move(tmp, target, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
            log.info("图片已缓存: url={}, bytes={}", url, bytes.length);
            return new MediaPayload(bytes, contentType, quote(key), false);
        }
    }

    private static String contentTypeOf(Path path) {
        String name = path.getFileName().toString().toLowerCase(Locale.ROOT);
        if (name.endsWith(".png")) {
            return "image/png";
        }
        if (name.endsWith(".webp")) {
            return "image/webp";
        }
        if (name.endsWith(".gif")) {
            return "image/gif";
        }
        return "image/jpeg";
    }

    private static String guessExtension(String url) {
        String lower = url.toLowerCase(Locale.ROOT);
        if (lower.contains(".png")) {
            return ".png";
        }
        if (lower.contains(".webp")) {
            return ".webp";
        }
        if (lower.contains(".gif")) {
            return ".gif";
        }
        return ".jpg";
    }

    private static String quote(String value) {
        return "\"" + value + "\"";
    }

    static String sha256(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(value.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            StringBuilder builder = new StringBuilder(hash.length * 2);
            for (byte item : hash) {
                builder.append(String.format("%02x", item));
            }
            return builder.toString();
        } catch (Exception exception) {
            throw new IllegalStateException("SHA-256 不可用", exception);
        }
    }

    @PreDestroy
    void shutdown() {
        httpClient.dispatcher().executorService().shutdown();
        httpClient.connectionPool().evictAll();
        try {
            TimeUnit.MILLISECONDS.sleep(50);
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
        }
    }
}
