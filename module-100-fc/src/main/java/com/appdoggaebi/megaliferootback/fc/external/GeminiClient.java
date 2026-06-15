package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.config.FcGeminiProperties;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.MediaType;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.Base64;
import java.util.List;
import java.util.Map;

/**
 * Gemini generateContent 호출.
 *
 * 폴백 전략 (프론트 saju-engine.ts 와 동일):
 *  1. flash 모델 즉시
 *  2. flash 모델 retry-delay-ms 후 재시도
 *  3. pro 모델 fallback
 *
 * 셋 다 실패 시 null 반환 → 호출자가 placeholder 처리.
 */
@Component
public class GeminiClient {

    private static final Logger log = LoggerFactory.getLogger(GeminiClient.class);

    private final FcGeminiProperties props;
    private final WebClient webClient;
    private final ObjectMapper mapper = new ObjectMapper();

    public GeminiClient(FcGeminiProperties props) {
        this.props = props;
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(120));
        this.webClient = WebClient.builder()
                .baseUrl(props.getBaseUrl())
                .clientConnector(new ReactorClientHttpConnector(http))
                .codecs(c -> c.defaultCodecs().maxInMemorySize(8 * 1024 * 1024))
                .build();
    }

    /**
     * 프롬프트를 보내고 JSON 텍스트(모델의 raw text)와 사용된 모델명을 반환.
     * 폴백 전부 실패 시 null.
     */
    public Result generate(String prompt) {
        return generateInternal(prompt, null, null);
    }

    /**
     * Pro 전용 텍스트 생성 — flash 폴백 없음, pro 1차 + retry 1회 (총 2회).
     * 응답 품질이 우선이고 latency 가 다소 늘어도 괜찮은 케이스(사주풀이 등)에 사용.
     */
    public Result generatePro(String prompt) {
        if (props.getApiKey() == null || props.getApiKey().isBlank()) {
            log.warn("[gemini] fc.gemini.api-key 미설정");
            return null;
        }
        String r1 = call(props.getProModel(), prompt, null, null);
        if (r1 != null) return new Result(r1, props.getProModel());
        try { Thread.sleep(props.getRetryDelayMs()); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); return null; }
        String r2 = call(props.getProModel(), prompt, null, null);
        if (r2 != null) return new Result(r2, props.getProModel());
        log.error("[gemini-pro] 모든 시도 실패");
        return null;
    }

    /**
     * 음성·이미지 등 멀티모달 입력과 함께 호출.
     * Gemini inlineData (base64) 사용 — 파일 크기 ~20MB 권장.
     *
     * @param prompt    텍스트 지시문
     * @param data      바이너리 (예: mp3 raw bytes)
     * @param mimeType  audio/mpeg / audio/wav / audio/mp4 등
     */
    public Result generateWithMedia(String prompt, byte[] data, String mimeType) {
        if (data == null || data.length == 0) return generateInternal(prompt, null, null);
        String base64 = Base64.getEncoder().encodeToString(data);
        return generateInternal(prompt, base64, mimeType);
    }

    /**
     * 다중 멀티모달 입력. 청구검토(진료내역서 + 약관 동시 첨부) 같은 케이스.
     * 각 part 는 (bytes, mimeType) 쌍. 총합 ~20MB 권장.
     */
    public Result generateWithMultipleMedia(String prompt, List<MediaPart> media) {
        if (media == null || media.isEmpty()) return generateInternal(prompt, null, null);
        return generateMultiInternal(prompt, encodeMedia(media), /*proOnly*/ false);
    }

    /**
     * Pro 전용 다중 멀티모달 — 청구 검토처럼 분석 품질이 우선이고
     * 속도/비용보다 정확도가 중요한 케이스에 사용. flash 폴백 없이 pro 만 1차 + 재시도 1회.
     */
    public Result generateWithMultipleMediaPro(String prompt, List<MediaPart> media) {
        if (media == null || media.isEmpty()) return generateInternal(prompt, null, null);
        return generateMultiInternal(prompt, encodeMedia(media), /*proOnly*/ true);
    }

    private List<Map<String, String>> encodeMedia(List<MediaPart> media) {
        // base64 1회 변환 후 재시도들 사이에 재사용 (CPU/메모리 절약)
        List<Map<String, String>> encoded = new java.util.ArrayList<>();
        for (MediaPart m : media) {
            if (m == null || m.data == null || m.data.length == 0) continue;
            encoded.add(Map.of(
                    "data", Base64.getEncoder().encodeToString(m.data),
                    "mimeType", m.mimeType
            ));
        }
        return encoded;
    }

    private Result generateMultiInternal(String prompt, List<Map<String, String>> encoded, boolean proOnly) {
        if (props.getApiKey() == null || props.getApiKey().isBlank()) {
            log.warn("[gemini] fc.gemini.api-key 미설정");
            return null;
        }
        if (proOnly) {
            // Pro 전용 — flash 폴백 없음. 1차 + retry 1회 (총 2회).
            String r1 = callMulti(props.getProModel(), prompt, encoded);
            if (r1 != null) return new Result(r1, props.getProModel());
            try { Thread.sleep(props.getRetryDelayMs()); }
            catch (InterruptedException e) { Thread.currentThread().interrupt(); return null; }
            String r2 = callMulti(props.getProModel(), prompt, encoded);
            if (r2 != null) return new Result(r2, props.getProModel());
            log.error("[gemini-multi-pro] 모든 시도 실패");
            return null;
        }
        String r1 = callMulti(props.getFlashModel(), prompt, encoded);
        if (r1 != null) return new Result(r1, props.getFlashModel());
        try { Thread.sleep(props.getRetryDelayMs()); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); return null; }
        String r2 = callMulti(props.getFlashModel(), prompt, encoded);
        if (r2 != null) return new Result(r2, props.getFlashModel());
        String r3 = callMulti(props.getProModel(), prompt, encoded);
        if (r3 != null) return new Result(r3, props.getProModel());
        log.error("[gemini-multi] 모든 시도 실패");
        return null;
    }

    private String callMulti(String model, String prompt, List<Map<String, String>> encoded) {
        try {
            List<Map<String, Object>> parts = new java.util.ArrayList<>();
            parts.add(Map.of("text", prompt));
            for (Map<String, String> m : encoded) {
                parts.add(Map.of("inlineData", Map.of("mimeType", m.get("mimeType"), "data", m.get("data"))));
            }
            Map<String, Object> body = Map.of(
                    "contents", List.of(Map.of("role", "user", "parts", parts)),
                    "generationConfig", Map.of(
                            "responseMimeType", "application/json",
                            // 분석·사실 작업이라 일관성 우선 (창의성 작업은 단일 call() 의 0.7 그대로).
                            "temperature", 0.25
                    )
            );
            String raw = webClient.post()
                    .uri(uri -> uri.path("/{model}:generateContent").queryParam("key", props.getApiKey()).build(model))
                    .contentType(MediaType.APPLICATION_JSON)
                    .bodyValue(body)
                    .retrieve()
                    .bodyToMono(String.class)
                    .block(Duration.ofSeconds(120));
            if (raw == null) { log.warn("[gemini-multi] {} empty", model); return null; }
            Map<String, Object> json = mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
            Object candidates = json.get("candidates");
            if (!(candidates instanceof List<?> list) || list.isEmpty()) return null;
            Object first = list.get(0);
            if (!(first instanceof Map<?, ?> firstMap)) return null;
            Object content = firstMap.get("content");
            if (!(content instanceof Map<?, ?> contentMap)) return null;
            Object respParts = contentMap.get("parts");
            if (!(respParts instanceof List<?> partsList) || partsList.isEmpty()) return null;
            Object firstPart = partsList.get(0);
            if (!(firstPart instanceof Map<?, ?> partMap)) return null;
            Object text = partMap.get("text");
            return text != null ? text.toString() : null;
        } catch (Exception e) {
            log.warn("[gemini-multi] {} 호출 실패: {}", model, e.getMessage());
            return null;
        }
    }

    /** (data, mimeType) 쌍. generateWithMultipleMedia 가 호출 시 자동 base64 인코딩. */
    public static final class MediaPart {
        public final byte[] data;
        public final String mimeType;
        public MediaPart(byte[] data, String mimeType) { this.data = data; this.mimeType = mimeType; }
    }

    private Result generateInternal(String prompt, String base64Data, String mimeType) {
        if (props.getApiKey() == null || props.getApiKey().isBlank()) {
            log.warn("[gemini] fc.gemini.api-key 미설정");
            return null;
        }

        String r1 = call(props.getFlashModel(), prompt, base64Data, mimeType);
        if (r1 != null) return new Result(r1, props.getFlashModel());

        try { Thread.sleep(props.getRetryDelayMs()); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); return null; }

        String r2 = call(props.getFlashModel(), prompt, base64Data, mimeType);
        if (r2 != null) return new Result(r2, props.getFlashModel());

        String r3 = call(props.getProModel(), prompt, base64Data, mimeType);
        if (r3 != null) return new Result(r3, props.getProModel());

        log.error("[gemini] 모든 시도 실패");
        return null;
    }

    private String call(String model, String prompt, String base64Data, String mimeType) {
        try {
            List<Map<String, Object>> parts = new java.util.ArrayList<>();
            parts.add(Map.of("text", prompt));
            if (base64Data != null && mimeType != null) {
                parts.add(Map.of("inlineData", Map.of("mimeType", mimeType, "data", base64Data)));
            }
            Map<String, Object> body = Map.of(
                    "contents", List.of(Map.of(
                            "role", "user",
                            "parts", parts
                    )),
                    "generationConfig", Map.of(
                            "responseMimeType", "application/json",
                            "temperature", 0.7
                    )
            );
            String raw = webClient.post()
                    .uri(uri -> uri.path("/{model}:generateContent").queryParam("key", props.getApiKey()).build(model))
                    .contentType(MediaType.APPLICATION_JSON)
                    .bodyValue(body)
                    .retrieve()
                    .bodyToMono(String.class)
                    .block(Duration.ofSeconds(120));
            if (raw == null) {
                log.warn("[saju] {} empty response", model);
                return null;
            }
            Map<String, Object> json = mapper.readValue(raw, new TypeReference<Map<String, Object>>() {});
            Object candidates = json.get("candidates");
            if (!(candidates instanceof List<?> list) || list.isEmpty()) {
                log.warn("[saju] {} no candidates", model);
                return null;
            }
            Object first = list.get(0);
            if (!(first instanceof Map<?, ?> firstMap)) return null;
            Object content = firstMap.get("content");
            if (!(content instanceof Map<?, ?> contentMap)) return null;
            Object respParts = contentMap.get("parts");
            if (!(respParts instanceof List<?> partsList) || partsList.isEmpty()) return null;
            Object firstPart = partsList.get(0);
            if (!(firstPart instanceof Map<?, ?> partMap)) return null;
            Object text = partMap.get("text");
            return text != null ? text.toString() : null;
        } catch (Exception e) {
            log.warn("[saju] {} 호출 실패: {}", model, e.getMessage());
            return null;
        }
    }

    public static final class Result {
        public final String text;
        public final String modelUsed;
        public Result(String text, String modelUsed) {
            this.text = text;
            this.modelUsed = modelUsed;
        }
    }
}
