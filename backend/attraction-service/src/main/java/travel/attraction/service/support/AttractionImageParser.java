package travel.attraction.service.support;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Objects;

/**
 * attraction.images 列解析器。
 *
 * <p>这一列是 TEXT，历史上出现过三种写法：JSON 数组字符串（当前种子数据）、逗号/竖线分隔的裸 URL、
 * 单个 URL。三种都要能吃下——漏一种，详情页画廊就会整块消失。
 */
@Slf4j
public final class AttractionImageParser {

    private static final ObjectMapper MAPPER = new ObjectMapper();

    private AttractionImageParser() {
    }

    public static List<String> parse(String raw) {
        if (raw == null || raw.isBlank()) {
            return Collections.emptyList();
        }
        String text = raw.trim();
        if (text.startsWith("[")) {
            try {
                List<String> parsed = MAPPER.readValue(text, new TypeReference<List<String>>() {
                });
                return parsed.stream()
                        .filter(Objects::nonNull)
                        .map(String::trim)
                        .filter(item -> !item.isEmpty())
                        .toList();
            } catch (Exception exception) {
                log.warn("景点图片字段解析失败，按分隔符兜底: {}", exception.getMessage());
                text = text.replaceAll("[\\[\\]\"]", "");
            }
        }
        return Arrays.stream(text.split("[,，|\\s]+"))
                .map(String::trim)
                .filter(item -> !item.isEmpty())
                .toList();
    }
}
