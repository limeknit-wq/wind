package com.appdoggaebi.megaliferootback.fc.ai.saju.client;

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
        HttpClient http = HttpClient.create().responseTimeout(Duration.ofSeconds(60));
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
        if (props.getApiKey() == null || props.getApiKey().isBlank()) {
            log.warn("[saju] fc.gemini.api-key 미설정 — 사주풀이 스킵");
            return null;
        }

        String r1 = call(props.getFlashModel(), prompt);
        if (r1 != null) return new Result(r1, props.getFlashModel());

        try { Thread.sleep(props.getRetryDelayMs()); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); return null; }

        String r2 = call(props.getFlashModel(), prompt);
        if (r2 != null) return new Result(r2, props.getFlashModel());

        String r3 = call(props.getProModel(), prompt);
        if (r3 != null) return new Result(r3, props.getProModel());

        log.error("[saju] 모든 시도 실패");
        return null;
    }

    private String call(String model, String prompt) {
        try {
            Map<String, Object> body = Map.of(
                    "contents", List.of(Map.of(
                            "role", "user",
                            "parts", List.of(Map.of("text", prompt))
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
                    .block(Duration.ofSeconds(60));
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
            Object parts = contentMap.get("parts");
            if (!(parts instanceof List<?> partsList) || partsList.isEmpty()) return null;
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
