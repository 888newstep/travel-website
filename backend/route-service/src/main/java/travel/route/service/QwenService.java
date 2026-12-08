package travel.route.service;

import com.alibaba.dashscope.aigc.generation.Generation;
import com.alibaba.dashscope.aigc.generation.GenerationParam;
import com.alibaba.dashscope.aigc.generation.GenerationResult;
import com.alibaba.dashscope.common.Message;
import com.alibaba.dashscope.common.Role;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.utils.AICacheManager;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

/**
 * 通义千问AI服务 - 带缓存优化
 */
@Service
public class QwenService {

    private static final Logger log = LoggerFactory.getLogger(QwenService.class);

    @Value("${ai.qwen.api-key:}")
    private String apiKey;

    @Value("${ai.qwen.model:qwen-plus}")
    private String model;

    @Value("${ai.qwen.temperature:0.7}")
    private Double temperature;

    @Value("${ai.qwen.max-tokens:2000}")
    private Integer maxTokens;

    @Value("${ai.qwen.enabled:true}")
    private Boolean enabled;

    /** OpenAI 兼容端点（dots / 魔搭 / 本地 LM Studio）；配置后优先于 DashScope */
    @Value("${ai.api-url:}")
    private String openAiBaseUrl;

    @Value("${ai.api-key:}")
    private String openAiApiKey;

    @Value("${ai.model:}")
    private String openAiModel;

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    private final AICacheManager cacheManager;

    public QwenService(AICacheManager cacheManager) {
        this.cacheManager = cacheManager;
    }

    /**
     * 智能对话 - 带缓存
     */
    public String chatCompletion(String userMessage, String systemPrompt) {
        ensureAvailable();

        // 使用缓存
        return cacheManager.getOrSetQACache(
                systemPrompt != null ? systemPrompt + "|" + userMessage : userMessage,
                () -> callQwenAPI(userMessage, systemPrompt)
        );
    }

    /**
     * 实际调用通义千问API
     */
    private String callQwenAPI(String userMessage, String systemPrompt) {
        ensureAvailable();
        // 优先走 OpenAI 兼容端点（dots 等），否则回退 DashScope SDK
        if (isOpenAiCompatible()) {
            return callOpenAiCompatible(userMessage, systemPrompt);
        }
        try {
            Generation gen = new Generation();

            List<Message> messages = new ArrayList<>();

            if (systemPrompt != null && !systemPrompt.isEmpty()) {
                Message systemMsg = Message.builder()
                        .role(Role.SYSTEM.getValue())
                        .content(systemPrompt)
                        .build();
                messages.add(systemMsg);
            }

            Message userMsg = Message.builder()
                    .role(Role.USER.getValue())
                    .content(userMessage)
                    .build();
            messages.add(userMsg);

            GenerationParam param = GenerationParam.builder()
                    .apiKey(apiKey)
                    .model(model)
                    .messages(messages)
                    .temperature(temperature.floatValue())
                    .maxTokens(maxTokens)
                    .resultFormat(GenerationParam.ResultFormat.MESSAGE)
                    .build();

            GenerationResult result = gen.call(param);
            String response = result.getOutput().getChoices().get(0).getMessage().getContent();
            if (response == null || response.isBlank()) {
                throw new IllegalStateException("通义千问返回空响应");
            }

            log.info("通义千问API调用成功，响应长度: {}", response.length());
            return response;

        } catch (Exception e) {
            log.error("通义千问API调用失败: {}", e.getMessage(), e);
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }

    /**
     * 旅行问答 - 带缓存
     */
    public String travelQA(String question) {
        String systemPrompt = "你是一个专业的旅游顾问，擅长提供旅行建议、景点介绍、行程规划等服务。请用中文回答，回答要简洁明了、实用性强。";
        return chatCompletion(question, systemPrompt);
    }

    /**
     * 推荐行程 - 带缓存
     */
    public String recommendItinerary(String destination, String preferences, int days, String budget) {
        ensureAvailable();
        return cacheManager.getOrSetItineraryCache(
                destination, days, preferences, budget,
                () -> {
                    String prompt = String.format(
                            "请根据以下需求生成一个%d天的旅行行程：\n" +
                                    "目的地：%s\n" +
                                    "用户偏好：%s\n" +
                                    "预算：%s\n\n" +
                                    "请以JSON格式返回，包含每天的行程安排、景点推荐、餐饮建议和交通方式。",
                            days, destination, preferences, budget
                    );

                    String systemPrompt = "你是一个专业的旅行规划师，擅长制定详细的旅行行程。请以JSON格式输出结果。";
                    return callQwenAPI(prompt, systemPrompt);
                }
        );
    }

    /**
     * 景点介绍生成 - 带缓存
     */
    public String generateAttractionIntro(String attractionName, String location) {
        ensureAvailable();
        return cacheManager.getOrSetAttractionIntroCache(
                (attractionName + location).hashCode(),
                () -> {
                    String prompt = String.format(
                            "请详细介绍%s（位于%s），包括：\n" +
                                    "1. 景点历史和文化背景\n" +
                                    "2. 主要特色和亮点\n" +
                                    "3. 最佳游览时间\n" +
                                    "4. 游览建议时长\n" +
                                    "5. 注意事项",
                            attractionName, location
                    );

                    String systemPrompt = "你是一个专业的旅游讲解员，擅长生动有趣地介绍景点。";
                    return callQwenAPI(prompt, systemPrompt);
                }
        );
    }

    /**
     * 旅行建议 - 带缓存
     */
    public String getTravelAdvice(String destination, String travelType) {
        ensureAvailable();
        String cacheKey = destination + "_" + travelType;
        return cacheManager.getOrSetQACache(
                cacheKey,
                () -> {
                    String prompt = String.format(
                            "我要去%s进行%s旅行，请给我一些实用的建议，包括：\n" +
                                    "1. 必去景点推荐\n" +
                                    "2. 当地美食推荐\n" +
                                    "3. 住宿建议\n" +
                                    "4. 交通出行提示\n" +
                                    "5. 注意事项和安全提示",
                            destination, travelType
                    );

                    String systemPrompt = "你是一个经验丰富的旅行达人，乐于分享实用的旅行建议。";
                    return callQwenAPI(prompt, systemPrompt);
                }
        );
    }

    /**
     * 客服回复生成 - 不缓存（每次对话上下文不同）
     */
    public String customerServiceReply(String userQuery, String context) {
        String prompt = String.format(
                "用户问题：%s\n" +
                        "上下文信息：%s\n\n" +
                        "请给出专业、友好的回复。",
                userQuery, context != null ? context : "无"
        );

        String systemPrompt = "你是一个专业的旅游客服代表，态度友好、专业，能够有效解决用户问题。";
        return callQwenAPI(prompt, systemPrompt);
    }

    /**
     * 多轮对话 - 不缓存（依赖对话历史）
     */
    public String multiTurnChat(List<Map<String, String>> conversationHistory, String newUserMessage) {
        ensureAvailable();

        try {
            Generation gen = new Generation();
            List<Message> messages = new ArrayList<>();

            for (Map<String, String> msg : conversationHistory) {
                Role role = "user".equals(msg.get("role")) ? Role.USER : Role.ASSISTANT;
                Message message = Message.builder()
                        .role(role.getValue())
                        .content(msg.get("content"))
                        .build();
                messages.add(message);
            }

            Message newMessage = Message.builder()
                    .role(Role.USER.getValue())
                    .content(newUserMessage)
                    .build();
            messages.add(newMessage);

            GenerationParam param = GenerationParam.builder()
                    .apiKey(apiKey)
                    .model(model)
                    .messages(messages)
                    .temperature(temperature.floatValue())
                    .maxTokens(maxTokens)
                    .resultFormat(GenerationParam.ResultFormat.MESSAGE)
                    .build();

            GenerationResult result = gen.call(param);
            String response = result.getOutput().getChoices().get(0).getMessage().getContent();
            if (response == null || response.isBlank()) {
                throw new IllegalStateException("通义千问返回空响应");
            }
            return response;

        } catch (Exception e) {
            log.error("多轮对话失败: {}", e.getMessage(), e);
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }

    /**
     * 文本摘要 - 带缓存
     */
    public String summarizeText(String text, int maxLength) {
        ensureAvailable();
        String cacheKey = "summary_" + text.hashCode() + "_" + maxLength;
        return cacheManager.getOrSetQACache(
                cacheKey,
                () -> {
                    String prompt = String.format(
                            "请将以下内容总结为%d字以内的摘要：\n\n%s",
                            maxLength, text
                    );

                    String systemPrompt = "你是一个专业的文本摘要生成器，能够准确提取关键信息。";
                    return callQwenAPI(prompt, systemPrompt);
                }
        );
    }

    /**
     * 情感分析 - 不缓存（结构化数据且需要实时性）
     */
    public Map<String, Object> analyzeSentiment(String text) {
        String prompt = String.format(
                "请分析以下文本的情感倾向，并以JSON格式返回结果，包含：\n" +
                        "1. sentiment: 情感类型（positive/negative/neutral）\n" +
                        "2. confidence: 置信度（0-1之间的小数）\n" +
                        "3. keywords: 关键词列表（数组格式）\n\n" +
                        "文本内容：%s",
                text
        );

        String systemPrompt = "你是一个情感分析专家，能够准确判断文本的情感倾向。请严格以JSON格式输出，不要包含其他文字。";
        String response = callQwenAPI(prompt, systemPrompt);

        // 解析 JSON 响应
        Map<String, Object> result = parseSentimentResponse(response);
        result.put("raw_response", response);
        result.put("source", "qwen");

        return result;
    }

    /**
     * 解析情感分析响应
     */
    private Map<String, Object> parseSentimentResponse(String jsonResponse) {
        Map<String, Object> result = new java.util.HashMap<>();

        try {
            com.fasterxml.jackson.databind.ObjectMapper mapper = new com.fasterxml.jackson.databind.ObjectMapper();
            @SuppressWarnings("unchecked")
            Map<String, Object> parsed = mapper.readValue(jsonResponse, Map.class);

            result.put("sentiment", parsed.get("sentiment"));
            result.put("confidence", parsed.get("confidence"));
            result.put("keywords", parsed.getOrDefault("keywords", new java.util.ArrayList<>()));
            result.put("success", true);

        } catch (Exception e) {
            log.error("通义千问情感分析响应解析失败: {}", e.getMessage(), e);
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }

        return result;
    }

    private void ensureAvailable() {
        if (isOpenAiCompatible()) {
            return;
        }
        if (!Boolean.TRUE.equals(enabled)) {
            log.warn("通义千问服务未启用");
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
        if (apiKey == null || apiKey.isBlank()) {
            log.warn("通义千问 API Key 未配置");
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }

    /**
     * 是否配置了 OpenAI 兼容端点（ai.api-url + ai.api-key 均非空）
     */
    private boolean isOpenAiCompatible() {
        return openAiBaseUrl != null && !openAiBaseUrl.isBlank()
                && openAiApiKey != null && !openAiApiKey.isBlank()
                && openAiModel != null && !openAiModel.isBlank();
    }

    /**
     * 多模态识图：把图片以 data URL 塞进 OpenAI 兼容协议的 image_url 消息。
     *
     * <p>为什么走这里而不是百度 AI：这套端点是项目里已经在用的模型通道，实测支持
     * 图片输入，能直接给出「画面里有什么」的自然语言描述；百度的场景/菜品/OCR 是三个
     * 独立接口，还得额外配 app-id/api-key/secret-key，而当前部署环境并没有这些凭据
     * （调用会直接报「获取 AccessToken 失败」）。
     *
     * @param imageData    图片字节
     * @param mimeType     图片 MIME（用于拼 data URL）
     * @param analysisType scene / dish / ocr
     */
    public String analyzeImage(byte[] imageData, String mimeType, String analysisType) {
        if (!isOpenAiCompatible()) {
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
        String prompt = switch (analysisType == null ? "scene" : analysisType.toLowerCase()) {
            case "dish" -> "识别这张图片里的菜品：先给菜名，再列主要食材，最后推测菜系。用中文分条回答，不要编造看不清的细节。";
            case "text", "ocr" -> "提取这张图片中的全部文字，按阅读顺序输出，不要翻译、不要总结；如果图片里没有文字，直接说明「图片中没有可识别的文字」。";
            default -> "识别这张图片：如果这是某个景点或地点，说出名称与所在城市（判断不出就说明不确定）；再列出画面里的显著特征。用中文分条回答。";
        };
        String dataUrl = "data:" + (mimeType == null || mimeType.isBlank() ? "image/jpeg" : mimeType)
                + ";base64," + Base64.getEncoder().encodeToString(imageData);
        try {
            Map<String, Object> body = new HashMap<>();
            body.put("model", openAiModel);
            List<Map<String, Object>> messages = new ArrayList<>();
            Map<String, Object> user = new HashMap<>();
            user.put("role", "user");
            List<Map<String, Object>> parts = new ArrayList<>();
            parts.add(Map.of("type", "text", "text", prompt));
            parts.add(Map.of("type", "image_url", "image_url", Map.of("url", dataUrl)));
            user.put("content", parts);
            messages.add(user);
            body.put("messages", messages);
            body.put("max_tokens", Math.max(maxTokens == null ? 0 : maxTokens, 800));

            String url = openAiBaseUrl.endsWith("/")
                    ? openAiBaseUrl + "chat/completions"
                    : openAiBaseUrl + "/chat/completions";
            OkHttpClient client = new OkHttpClient.Builder()
                    .connectTimeout(30, TimeUnit.SECONDS)
                    .readTimeout(180, TimeUnit.SECONDS)
                    .writeTimeout(30, TimeUnit.SECONDS)
                    .build();
            Request request = new Request.Builder()
                    .url(url)
                    .addHeader("Authorization", "Bearer " + openAiApiKey)
                    .addHeader("Content-Type", "application/json")
                    .post(RequestBody.create(OBJECT_MAPPER.writeValueAsString(body), MediaType.parse("application/json")))
                    .build();
            try (Response response = client.newCall(request).execute()) {
                if (!response.isSuccessful() || response.body() == null) {
                    throw new IOException("识图请求失败: status=" + response.code());
                }
                JsonNode root = OBJECT_MAPPER.readTree(response.body().string());
                JsonNode message = root.path("choices").path(0).path("message");
                String content = message.path("content").asText();
                if (content == null || content.isBlank()) {
                    content = message.path("reasoning_content").asText();
                }
                if (content == null || content.isBlank()) {
                    throw new IOException("识图响应内容为空");
                }
                log.info("多模态识图成功: type={}, 响应长度={}", analysisType, content.length());
                return content;
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("多模态识图失败: type={}, error={}", analysisType, e.getMessage());
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }

    /**
     * 调用 OpenAI 兼容端点（dots / 魔搭 / 本地 LM Studio）。
     * 兼容 content 为空但 reasoning_content 有值的返回（部分推理模型）。
     */
    private String callOpenAiCompatible(String userMessage, String systemPrompt) {
        String url = openAiBaseUrl.endsWith("/")
                ? openAiBaseUrl + "chat/completions"
                : openAiBaseUrl + "/chat/completions";
        try {
            Map<String, Object> body = new HashMap<>();
            body.put("model", openAiModel);
            List<Map<String, String>> messages = new ArrayList<>();
            if (systemPrompt != null && !systemPrompt.isBlank()) {
                Map<String, String> sys = new HashMap<>();
                sys.put("role", "system");
                sys.put("content", systemPrompt);
                messages.add(sys);
            }
            Map<String, String> user = new HashMap<>();
            user.put("role", "user");
            user.put("content", userMessage);
            messages.add(user);
            body.put("messages", messages);
            body.put("temperature", temperature);
            body.put("max_tokens", maxTokens);

            OkHttpClient client = new OkHttpClient.Builder()
                    .connectTimeout(30, TimeUnit.SECONDS)
                    .readTimeout(180, TimeUnit.SECONDS)
                    .writeTimeout(30, TimeUnit.SECONDS)
                    .build();
            Request request = new Request.Builder()
                    .url(url)
                    .addHeader("Authorization", "Bearer " + openAiApiKey)
                    .addHeader("Content-Type", "application/json")
                    .post(RequestBody.create(OBJECT_MAPPER.writeValueAsString(body), MediaType.parse("application/json")))
                    .build();

            try (Response response = client.newCall(request).execute()) {
                if (!response.isSuccessful() || response.body() == null) {
                    throw new IOException("OpenAI-compatible request failed: status=" + response.code());
                }
                JsonNode root = OBJECT_MAPPER.readTree(response.body().string());
                JsonNode choices = root.path("choices");
                if (!choices.isArray() || choices.isEmpty()) {
                    throw new IOException("OpenAI-compatible response has no choices");
                }
                JsonNode message = choices.get(0).path("message");
                String content = message.path("content").asText();
                if (content == null || content.isBlank()) {
                    content = message.path("reasoning_content").asText();
                }
                if (content == null || content.isBlank()) {
                    throw new IOException("OpenAI-compatible response content is empty");
                }
                log.info("OpenAI 兼容 API 调用成功: model={}, 响应长度={}", openAiModel, content.length());
                return content;
            }
        } catch (Exception e) {
            log.error("OpenAI 兼容 API 调用失败: url={}, error={}", url, e.getMessage(), e);
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }
}
