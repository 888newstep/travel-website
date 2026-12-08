package travel.attraction.controller;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import travel.attraction.service.support.MediaCacheService;

import java.time.Duration;

/**
 * 外链图片代理：`GET /attractions/media/image?src=<原始图片地址>`。
 *
 * <p>前端把历史数据里的 picsum 外链统一指向这里，由服务端做一次拉取 + 本地缓存，
 * 后续请求直接本机返回。响应带强缓存（immutable）+ ETag，浏览器侧二次访问不再请求。
 *
 * <p>放在 {@code /attractions/} 前缀下是为了复用网关既有的公开读路由与鉴权白名单，
 * 不需要为新接口再开一条网关规则。
 */
@Slf4j
@RestController
@RequestMapping("/attractions/media")
@RequiredArgsConstructor
public class MediaProxyController {

    private static final CacheControl IMMUTABLE = CacheControl.maxAge(Duration.ofDays(30)).cachePublic().immutable();

    private final MediaCacheService mediaCacheService;

    /**
     * 随服务部署的本地图片（菜系示意图等）：`GET /attractions/media/local/{name}`。
     *
     * <p>这些图不存在外链慢的问题，直接读磁盘；文件名强校验，避免路径穿越。
     */
    @GetMapping("/local/{name}")
    public ResponseEntity<byte[]> localImage(@PathVariable("name") String name,
                                             @RequestHeader(value = HttpHeaders.IF_NONE_MATCH, required = false) String ifNoneMatch) {
        MediaCacheService.MediaPayload payload = mediaCacheService.readLocal(name);
        if (payload == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        if (ifNoneMatch != null && ifNoneMatch.contains(payload.etag().replace("\"", ""))) {
            return ResponseEntity.status(HttpStatus.NOT_MODIFIED).eTag(payload.etag()).cacheControl(IMMUTABLE).build();
        }
        MediaType mediaType;
        try {
            mediaType = MediaType.parseMediaType(payload.contentType());
        } catch (RuntimeException exception) {
            mediaType = MediaType.IMAGE_JPEG;
        }
        return ResponseEntity.ok()
                .contentType(mediaType)
                .eTag(payload.etag())
                .cacheControl(IMMUTABLE)
                .header("X-Cache", "LOCAL")
                .body(payload.body());
    }

    @GetMapping("/image")
    public ResponseEntity<byte[]> proxyImage(@RequestParam("src") String src,
                                             @RequestHeader(value = HttpHeaders.IF_NONE_MATCH, required = false) String ifNoneMatch) {
        if (!mediaCacheService.isAllowed(src)) {
            // 不在白名单：明确拒绝而不是静默返回空图，避免这个接口变成任意 URL 的取数入口
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }

        MediaCacheService.MediaPayload payload = mediaCacheService.fetch(src);
        if (payload == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }

        if (ifNoneMatch != null && ifNoneMatch.contains(payload.etag().replace("\"", ""))) {
            return ResponseEntity.status(HttpStatus.NOT_MODIFIED)
                    .eTag(payload.etag())
                    .cacheControl(IMMUTABLE)
                    .build();
        }

        MediaType mediaType;
        try {
            mediaType = MediaType.parseMediaType(payload.contentType());
        } catch (RuntimeException exception) {
            mediaType = MediaType.IMAGE_JPEG;
        }

        return ResponseEntity.ok()
                .contentType(mediaType)
                .eTag(payload.etag())
                .cacheControl(IMMUTABLE)
                .header("X-Cache", payload.cacheHit() ? "HIT" : "MISS")
                .body(payload.body());
    }
}
