package travel.attraction.service;

import org.junit.jupiter.api.Test;
import travel.attraction.service.support.AttractionImageParser;
import travel.attraction.service.support.MediaCacheService;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 景点图片解析与代理白名单的边界测试。
 *
 * <p>两个点曾在线上出过问题：详情页画廊整块消失（接口返回空数组）、
 * 图片代理若无 host 白名单就会变成任意 URL 的取数入口。
 */
class ImageParsingAndProxyTest {

    @Test
    void JSON数组字符串能解析成图片列表() {
        List<String> images = AttractionImageParser.parse(
                "[\"https://picsum.photos/seed/a/800/500\",\"https://picsum.photos/seed/b/800/500\"]");
        assertEquals(2, images.size());
        assertEquals("https://picsum.photos/seed/a/800/500", images.get(0));
    }

    @Test
    void 逗号或竖线分隔的裸URL也能解析() {
        assertEquals(2, AttractionImageParser.parse("https://a.com/1.jpg, https://a.com/2.jpg").size());
        assertEquals(2, AttractionImageParser.parse("https://a.com/1.jpg|https://a.com/2.jpg").size());
    }

    @Test
    void 单个URL与空值边界() {
        assertEquals(1, AttractionImageParser.parse("https://a.com/1.jpg").size());
        assertTrue(AttractionImageParser.parse("").isEmpty());
        assertTrue(AttractionImageParser.parse(null).isEmpty());
    }

    @Test
    void 损坏的JSON按分隔符兜底而不是抛异常() {
        List<String> images = AttractionImageParser.parse("[\"https://a.com/1.jpg\",");
        assertFalse(images.isEmpty());
    }

    @Test
    void 代理只放行白名单协议与域名() {
        MediaCacheService service = new MediaCacheService(
                System.getProperty("java.io.tmpdir") + "/travel-media-test",
                "picsum.photos,fastly.picsum.photos");
        assertTrue(service.isAllowed("https://picsum.photos/seed/a/800/500"));
        assertTrue(service.isAllowed("https://fastly.picsum.photos/id/25/800/500.jpg"));
        assertFalse(service.isAllowed("http://127.0.0.1:8080/admin"));
        assertFalse(service.isAllowed("file:///etc/passwd"));
        assertFalse(service.isAllowed("https://evil.example.com/a.jpg"));
        assertFalse(service.isAllowed(null));
    }
}
