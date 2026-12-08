package travel.route.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import travel.common.exception.BusinessException;
import travel.common.exception.GlobalExceptionHandler;
import travel.route.service.BaiduAIService;
import travel.route.service.QwenService;

import java.nio.charset.StandardCharsets;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class AIImageControllerTest {

    /** 最小可用的 PNG 头 + 填充，只要文件头能被识别成图片即可。 */
    private static final byte[] PNG_BYTES = pngBytes();

    private BaiduAIService baiduAIService;
    private QwenService qwenService;
    private MockMvc mockMvc;
    private AIImageController controller;

    @BeforeEach
    void setUp() {
        baiduAIService = mock(BaiduAIService.class);
        qwenService = mock(QwenService.class);
        controller = new AIImageController(baiduAIService, qwenService, new ObjectMapper());
        mockMvc = MockMvcBuilders.standaloneSetup(controller)
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
    }

    private static byte[] pngBytes() {
        byte[] bytes = new byte[16];
        bytes[0] = (byte) 0x89;
        bytes[1] = 'P';
        bytes[2] = 'N';
        bytes[3] = 'G';
        return bytes;
    }

    @Test
    void shouldRejectRemoteImageWhenAllowlistIsEmpty() throws Exception {
        ReflectionTestUtils.setField(controller, "allowedImageHosts", "");

        mockMvc.perform(post("/ai/image-analysis")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"imageUrl":"https://cdn.example.com/a.jpg","analysisType":"scene"}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(4006));

        verifyNoInteractions(baiduAIService);
    }

    @Test
    void shouldRejectPrivateAddressEvenWhenHostIsAllowlisted() throws Exception {
        ReflectionTestUtils.setField(controller, "allowedImageHosts", "127.0.0.1");

        mockMvc.perform(post("/ai/image-analysis")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"imageUrl":"http://127.0.0.1/internal.jpg","analysisType":"scene"}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(4006));

        verifyNoInteractions(baiduAIService);
    }

    @Test
    void shouldAnalyzeUploadedImageWithMultimodalModel() throws Exception {
        when(qwenService.analyzeImage(any(), anyString(), anyString())).thenReturn("湘菜 · 炊烟时代(步行街店)");
        MockMultipartFile file = new MockMultipartFile("file", "rest.png", "image/png", PNG_BYTES);

        mockMvc.perform(multipart("/ai/image-analysis/upload").file(file).param("analysisType", "ocr"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.success").value(true))
                .andExpect(jsonPath("$.data.analysisType").value("ocr"))
                .andExpect(jsonPath("$.data.details.识别结果").value("湘菜 · 炊烟时代(步行街店)"));

        verifyNoInteractions(baiduAIService);
    }

    @Test
    void shouldRejectNonImageContentEvenIfContentTypeSaysImage() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "fake.png", "image/png", "not-an-image".getBytes(StandardCharsets.UTF_8));

        mockMvc.perform(multipart("/ai/image-analysis/upload").file(file).param("analysisType", "scene"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(4006));

        verifyNoInteractions(baiduAIService, qwenService);
    }

    @Test
    void shouldRejectEmptyUpload() throws Exception {
        MockMultipartFile file = new MockMultipartFile("file", "empty.png", "image/png", new byte[0]);

        mockMvc.perform(multipart("/ai/image-analysis/upload").file(file))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(baiduAIService, qwenService);
    }

    @Test
    void shouldFallbackToBaiduWhenMultimodalUnavailable() throws Exception {
        when(qwenService.analyzeImage(any(), anyString(), anyString()))
                .thenThrow(new BusinessException(travel.common.enums.ErrorCodeEnum.SYSTEM_DEPENDENCY_ERROR));
        when(baiduAIService.recognizeScene(any())).thenReturn(java.util.Map.of("success", false));
        MockMultipartFile file = new MockMultipartFile("file", "rest.png", "image/png", PNG_BYTES);

        mockMvc.perform(multipart("/ai/image-analysis/upload").file(file).param("analysisType", "scene"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(4007));
    }
}
