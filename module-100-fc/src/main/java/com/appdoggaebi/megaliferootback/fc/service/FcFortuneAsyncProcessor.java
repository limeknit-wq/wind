package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFortune;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcFortuneQdslRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * FC 운세 Gemini 호출 + DB 업데이트 — 비동기 처리 분리 빈.
 *
 * <p>{@link FcFortuneService} 에서 {@code CompletableFuture.runAsync()} 로 호출.
 * Spring 프록시 통해서 호출돼야 @Transactional 이 적용되므로 별도 빈으로 분리.
 * REQUIRES_NEW 로 자체 트랜잭션 — 호출자(GET 요청 트랜잭션)와 격리.
 */
@Component
@RequiredArgsConstructor
public class FcFortuneAsyncProcessor {

    private static final Logger log = LoggerFactory.getLogger(FcFortuneAsyncProcessor.class);
    private final FcFortuneQdslRepository repository;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 비동기 트리거 진입점. Gemini 호출 → 결과 파싱 → row 업데이트.
     * 어떤 예외도 컨트롤러로 전파되지 않게 try/catch 로 감싸고 row 를 FAILED 로 마킹.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void processGemini(Long fortuneId, String birthDate, String today) {
        FcFortune row = repository.findById(fortuneId).orElse(null);
        if (row == null) {
            log.warn("[Fortune.async] row not found id={}", fortuneId);
            return;
        }
        String prompt = buildPrompt(birthDate, today);
        log.info("[Fortune.async] start id={} employee={} date={}", fortuneId, row.getEmployeeCode(), today);
        try {
            GeminiClient.Result result = geminiClient.generate(prompt);
            if (result == null || result.text == null || result.text.isBlank()) {
                row.markFailed("Gemini 응답 없음");
                log.warn("[Fortune.async] empty Gemini result id={}", fortuneId);
                return;
            }
            JsonNode json = extractJson(result.text);
            if (json == null) {
                row.markFailed("응답 JSON 파싱 실패");
                log.warn("[Fortune.async] JSON parse fail id={} text={}", fortuneId, truncate(result.text, 200));
                return;
            }
            row.markReady(
                    intOrNull(json, "overallScore"),
                    textOrNull(json, "overall"),
                    textOrNull(json, "sales"),
                    textOrNull(json, "relationship"),
                    textOrNull(json, "wealth"),
                    textOrNull(json, "health"),
                    textOrNull(json, "advice"),
                    deepText(json, "luckyColor", "name"),
                    deepText(json, "luckyColor", "hex"),
                    intOrNull(json, "luckyNumber"),
                    textOrNull(json, "luckyDirection"),
                    textOrNull(json, "luckyTime"),
                    result.text
            );
            log.info("[Fortune.async] ready id={} model={}", fortuneId, result.modelUsed);
        } catch (Exception e) {
            row.markFailed(e.getMessage());
            log.error("[Fortune.async] failure id={} : {}", fortuneId, e.toString());
        }
    }

    // ── 헬퍼 ─────────────────────────────────────────────

    private String buildPrompt(String birthDate, String today) {
        return """
                [사원 정보]
                - 생년월일: %s
                - 오늘 날짜: %s

                위 정보를 바탕으로 보험설계사(FC) 본인을 위한 오늘 직장운세를 JSON 으로만 응답해주세요.
                마크다운 코드블록(```) 없이 순수 JSON 만 출력.

                스키마:
                {
                  "overallScore": 0~100 정수,
                  "overall": "종합운 2~3문장",
                  "sales": "영업운 2~3문장 (고객 미팅·계약 관점)",
                  "relationship": "인간관계운 2~3문장",
                  "wealth": "재물운 2~3문장",
                  "health": "건강운 2~3문장",
                  "advice": "카드 노출용 한 줄 (30자 이내, 오늘 actionable)",
                  "luckyColor": { "name": "한글 색이름", "hex": "#RRGGBB" },
                  "luckyNumber": 1~99 정수,
                  "luckyDirection": "동/서/남/북/동남 등",
                  "luckyTime": "오전 9시 / 오후 2시 같은 표기"
                }

                톤: 친근하고 긍정적, 이모지 1~2개 자연스럽게 본문에 포함.
                생년월일이 비어있어도 오늘 날짜만 가지고 generic 운세 생성.
                """.formatted(birthDate == null ? "(미상)" : birthDate, today);
    }

    /** Gemini 가 ```json``` 블록을 포함해 줄 수도 있어 첫 { ~ 마지막 } 추출. */
    private JsonNode extractJson(String text) {
        try {
            int start = text.indexOf('{');
            int end = text.lastIndexOf('}');
            if (start < 0 || end < start) return null;
            String slice = text.substring(start, end + 1);
            return mapper.readTree(slice);
        } catch (Exception e) {
            return null;
        }
    }

    private String textOrNull(JsonNode n, String field) {
        JsonNode v = n.get(field);
        return v == null || v.isNull() ? null : v.asText(null);
    }

    private Integer intOrNull(JsonNode n, String field) {
        JsonNode v = n.get(field);
        return v == null || v.isNull() || !v.canConvertToInt() ? null : v.asInt();
    }

    private String deepText(JsonNode n, String parent, String child) {
        JsonNode p = n.get(parent);
        if (p == null || p.isNull()) return null;
        JsonNode c = p.get(child);
        return c == null || c.isNull() ? null : c.asText(null);
    }

    private String truncate(String s, int max) {
        if (s == null) return null;
        return s.length() <= max ? s : s.substring(0, max) + "...";
    }
}
