package travel.route.controller;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import travel.common.enums.ErrorCodeEnum;
import travel.common.exception.BusinessException;
import travel.common.utils.Result;
import travel.route.dto.ai.AIAnalyzeImageRequest;
import travel.route.dto.ai.AIAnalyzeImageResponse;
import travel.route.dto.ai.AIImageAnalysisType;
import travel.route.service.AIImageAnalysisResponseSupport;
import travel.route.service.BaiduAIService;
import travel.route.service.QwenService;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.Arrays;
import java.util.stream.Collectors;
import java.net.HttpURLConnection;
import java.net.InetAddress;
import java.net.URL;

@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
public class AIImageController {

    private static final Logger log = LoggerFactory.getLogger(AIImageController.class);
    private final BaiduAIService baiduAIService;
    private final QwenService qwenService;
    private final ObjectMapper objectMapper;

    @Value("${travel.ai.image.allowed-hosts:${AI_IMAGE_ALLOWED_HOSTS:}}")
    private String allowedImageHosts;

    private static final int MAX_IMAGE_BYTES = 10 * 1024 * 1024;

    @GetMapping("/image-analysis/types")
    @Operation(summary = "获取图像分析类型", description = "返回可用的图像分析类型列表")
    public Result<List<AIImageAnalysisType>> getImageAnalysisTypes() {
        List<AIImageAnalysisType> types = List.of(
                new AIImageAnalysisType("scene", "场景识别"),
                new AIImageAnalysisType("dish", "菜品识别"),
                new AIImageAnalysisType("ocr", "文字识别")
        );
        return Result.success("获取图像分析类型成功", types);
    }

    @PostMapping("/image-analysis")
    @Operation(summary = "图像分析", description = "使用百度AI进行图像识别和分析")
    public Result<AIAnalyzeImageResponse> analyzeImage(@Valid @RequestBody AIAnalyzeImageRequest request) {
        log.info("图像分析请求: analysisType={}", request.getAnalysisType());
        byte[] imageData = downloadImageFromUrl(request.getImageUrl());
        return analyzeBytes(imageData, request.getAnalysisType());
    }

    /**
     * 直接上传图片文件做识别。
     *
     * <p>之前只能「输入图片地址」，等于让用户先把手机里的照片传到某个公网图床再贴链接，旅行场景里
     * 根本用不起来；URL 入口还必须靠域名白名单 + 内网 IP 嗅探来防 SSRF。上传入口不需要网络取图，
     * 只需确认「传上来的确实是图片」：content-type 是客户端自报的，再按文件头复核一次。
     */
    @PostMapping(value = "/image-analysis/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @Operation(summary = "图像分析（文件上传）", description = "直接上传本地图片做识别，不需要先传图床")
    public Result<AIAnalyzeImageResponse> analyzeImageUpload(
            @RequestPart("file") MultipartFile file,
            @RequestParam(value = "analysisType", required = false) String analysisType) {
        if (file == null || file.isEmpty()) {
            throw new BusinessException(ErrorCodeEnum.PARAM_ERROR);
        }
        if (file.getSize() > MAX_IMAGE_BYTES) {
            throw new BusinessException(ErrorCodeEnum.PARAM_LENGTH_ERROR);
        }
        String contentType = file.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("image/")) {
            throw new BusinessException(4006, "请上传图片文件（jpg/png/webp/gif/bmp）");
        }
        byte[] imageData;
        try {
            imageData = file.getBytes();
        } catch (IOException exception) {
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
        if (!looksLikeImage(imageData)) {
            throw new BusinessException(4006, "文件内容不是可识别的图片格式");
        }
        log.info("图像上传分析: analysisType={}, bytes={}", analysisType, imageData.length);
        return analyzeBytes(imageData, analysisType);
    }

    /**
     * 两个入口（拉远程图 / 上传文件）拿到字节后走同一套识别逻辑。
     *
     * <p>优先用多模态模型：它能直接回答「画面里有什么」，比百度那三个专用接口（场景分类 /
     * 菜品 / OCR）信息量更大，而且不用另配一套凭据。百度作为兜底，只有真配了
     * app-id/api-key/secret-key 时才走得到。
     */
    private Result<AIAnalyzeImageResponse> analyzeBytes(byte[] imageData, String rawAnalysisType) {
        String analysisType = rawAnalysisType != null ? rawAnalysisType : "scene";
        try {
            String description = qwenService.analyzeImage(imageData, sniffMimeType(imageData), analysisType);
            Map<String, JsonNode> details = Map.of(
                    "识别结果", objectMapper.getNodeFactory().textNode(description),
                    "分析类型", objectMapper.getNodeFactory().textNode(analysisType));
            return Result.success("图像分析成功", AIAnalyzeImageResponse.builder()
                    .success(true)
                    .analysisType(analysisType)
                    .details(details)
                    .error(null)
                    .build());
        } catch (BusinessException multimodalFailure) {
            log.warn("多模态识图不可用，尝试百度 AI 兜底: {}", multimodalFailure.getMessage());
        }

        Map<String, Object> result = switch (analysisType.toLowerCase()) {
            case "dish" -> baiduAIService.recognizeDish(imageData);
            case "text", "ocr" -> baiduAIService.recognizeText(imageData);
            default -> baiduAIService.recognizeScene(imageData);
        };
        if (result == null || !Boolean.TRUE.equals(result.get("success"))) {
            throw new BusinessException(4007, "图像识别暂不可用：多模态模型未响应，且百度 AI 凭据未配置");
        }
        return Result.success("图像分析成功", buildAnalyzeImageResponse(result, analysisType));
    }

    /** 按文件头推断 MIME，用于拼 data URL（客户端自报的 content-type 不可全信）。 */
    private String sniffMimeType(byte[] data) {
        if (data == null || data.length < 12) {
            return "image/jpeg";
        }
        int b0 = data[0] & 0xFF;
        if (b0 == 0xFF && (data[1] & 0xFF) == 0xD8) {
            return "image/jpeg";
        }
        if (b0 == 0x89 && data[1] == 'P' && data[2] == 'N' && data[3] == 'G') {
            return "image/png";
        }
        if (data[0] == 'G' && data[1] == 'I' && data[2] == 'F') {
            return "image/gif";
        }
        if (data[0] == 'B' && data[1] == 'M') {
            return "image/bmp";
        }
        return "image/jpeg";
    }

    /** 按文件头判断常见图片格式（JPEG/PNG/GIF/BMP/WEBP）。 */
    private boolean looksLikeImage(byte[] data) {
        if (data == null || data.length < 12) {
            return false;
        }
        int b0 = data[0] & 0xFF;
        int b1 = data[1] & 0xFF;
        if (b0 == 0xFF && b1 == 0xD8) {
            return true; // JPEG
        }
        if (b0 == 0x89 && data[1] == 'P' && data[2] == 'N' && data[3] == 'G') {
            return true; // PNG
        }
        if (data[0] == 'G' && data[1] == 'I' && data[2] == 'F') {
            return true; // GIF
        }
        if (data[0] == 'B' && data[1] == 'M') {
            return true; // BMP
        }
        return data[0] == 'R' && data[1] == 'I' && data[2] == 'F' && data[3] == 'F'
                && data[8] == 'W' && data[9] == 'E' && data[10] == 'B' && data[11] == 'P'; // WEBP
    }

    private AIAnalyzeImageResponse buildAnalyzeImageResponse(Map<String, Object> result, String analysisType) {
        Map<String, JsonNode> details = AIImageAnalysisResponseSupport.toDynamicDetails(result, objectMapper);
        return AIAnalyzeImageResponse.builder()
                .success(result != null && Boolean.TRUE.equals(result.get("success")))
                .analysisType(analysisType)
                .details(details)
                .error(null)
                .build();
    }

    private byte[] downloadImageFromUrl(String imageUrl) {
        try {
            URL url = new URL(imageUrl);
            if (!"http".equalsIgnoreCase(url.getProtocol()) && !"https".equalsIgnoreCase(url.getProtocol())) {
                throw new BusinessException(ErrorCodeEnum.PARAM_FORMAT_ERROR);
            }
            Set<String> allowedHosts = Arrays.stream(allowedImageHosts.split(","))
                    .map(String::trim)
                    .filter(value -> !value.isEmpty())
                    .map(String::toLowerCase)
                    .collect(Collectors.toSet());
            String host = url.getHost().toLowerCase();
            if (allowedHosts.isEmpty() || !allowedHosts.contains(host)) {
                throw new BusinessException(4006, "图片地址不在允许的域名列表中");
            }
            for (InetAddress address : InetAddress.getAllByName(host)) {
                if (address.isAnyLocalAddress() || address.isLoopbackAddress()
                        || address.isLinkLocalAddress() || address.isSiteLocalAddress()
                        || address.isMulticastAddress()) {
                    throw new BusinessException(4006, "图片地址不可访问内网资源");
                }
            }
            HttpURLConnection connection = (HttpURLConnection) url.openConnection();
            connection.setInstanceFollowRedirects(false);
            connection.setConnectTimeout(5_000);
            connection.setReadTimeout(10_000);
            connection.setRequestProperty("Accept", "image/*");
            int status = connection.getResponseCode();
            if (status < 200 || status >= 300) {
                throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
            }
            String contentType = connection.getContentType();
            if (contentType == null || !contentType.toLowerCase().startsWith("image/")) {
                throw new BusinessException(4006, "远程资源不是图片");
            }
            long contentLength = connection.getContentLengthLong();
            if (contentLength > MAX_IMAGE_BYTES) {
                throw new BusinessException(ErrorCodeEnum.PARAM_LENGTH_ERROR);
            }
            try (java.io.InputStream inputStream = connection.getInputStream()) {
                byte[] imageData = inputStream.readNBytes(MAX_IMAGE_BYTES + 1);
                if (imageData.length > MAX_IMAGE_BYTES) {
                    throw new BusinessException(ErrorCodeEnum.PARAM_LENGTH_ERROR);
                }
                return imageData;
            } finally {
                connection.disconnect();
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            throw new BusinessException(ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR);
        }
    }
}
