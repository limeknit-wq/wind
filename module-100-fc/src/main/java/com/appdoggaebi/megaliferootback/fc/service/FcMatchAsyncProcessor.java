package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMatch;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcProfileResponse;
import com.appdoggaebi.megaliferootback.fc.external.GeminiClient;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcMatchQdslRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 영업궁합 Gemini 호출 + DB 업데이트 — 비동기 처리 분리 빈 (운세 패턴 동일).
 *
 * <p>{@link FcMatchService} 에서 {@code CompletableFuture.runAsync()} 로 호출.
 * Spring 프록시 통해서 호출돼야 @Transactional 이 적용되므로 별도 빈으로 분리.
 * REQUIRES_NEW 로 자체 트랜잭션 — 호출자(GET 요청 트랜잭션)와 격리.
 */
@Component
@RequiredArgsConstructor
public class FcMatchAsyncProcessor {

    private static final Logger log = LoggerFactory.getLogger(FcMatchAsyncProcessor.class);
    private static final int RECENT_CONTACT_LIMIT = 30;

    private final FcMatchQdslRepository matchRepository;
    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcProfileService profileService;
    private final GeminiClient geminiClient;
    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 비동기 진입점. FC 본인 + 고객 + 접촉 fetch → 프롬프트 → Gemini → row UPDATE.
     * 어떤 예외도 컨트롤러로 전파되지 않게 try/catch 로 감싸고 FAILED 마킹.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void processGemini(Long matchId) {
        FcMatch row = matchRepository.findById(matchId).orElse(null);
        if (row == null) {
            log.warn("[Match.async] row not found id={}", matchId);
            return;
        }
        if (row.getCustomerId() == null) {
            row.markFailed("고객 정보 없음 (selector 결과 없음)");
            return;
        }
        try {
            // 사원마스터에 본인 row 없는 경우(테스트 계정 등)는 fallback 으로 빈 프로필 사용 → 분석 진행
            FcProfileResponse fc;
            try {
                fc = profileService.getProfile(row.getManagerEmployeeCode());
            } catch (Exception e) {
                log.warn("[Match.async] FC profile lookup failed (proceeding with empty profile) emp={}: {}",
                        row.getManagerEmployeeCode(), e.toString());
                fc = new FcProfileResponse(row.getManagerEmployeeCode(),
                        null, null, null, null, null, null, null, null, null, null);
            }
            FcCustomer customer = customerRepository
                    .findOwnedById(row.getCustomerId(), row.getManagerEmployeeCode())
                    .orElse(null);
            if (customer == null) {
                row.markFailed("고객을 찾을 수 없거나 본인 소유 아님");
                return;
            }
            List<FcCustomerContact> contacts = contactRepository.findByCustomerIdAsc(customer.getId());
            // 최근 30건, 신규 → 과거 순
            List<FcCustomerContact> recent = new ArrayList<>(contacts);
            Collections.reverse(recent);
            if (recent.size() > RECENT_CONTACT_LIMIT) recent = recent.subList(0, RECENT_CONTACT_LIMIT);

            String prompt = FcMatchPromptBuilder.build(fc, customer, recent);
            log.info("[Match.async] start id={} manager={} customer={} contacts={}",
                    matchId, row.getManagerEmployeeCode(), customer.getId(), recent.size());

            GeminiClient.Result result = geminiClient.generate(prompt);
            if (result == null || result.text == null || result.text.isBlank()) {
                row.markFailed("Gemini 응답 없음");
                return;
            }
            JsonNode json = extractJson(result.text);
            if (json == null) {
                row.markFailed("응답 JSON 파싱 실패");
                log.warn("[Match.async] JSON parse fail id={} text={}", matchId, truncate(result.text, 200));
                return;
            }
            row.markReady(
                    intOrNull(json, "expectedSuccessRate"),
                    intOrNull(json, "matchScore"),
                    joinTraits(json),
                    textOrNull(json, "productSuggestion"),
                    textOrNull(json, "strategy"),
                    textOrNull(json, "caution"),
                    result.text
            );
            log.info("[Match.async] ready id={} model={}", matchId, result.modelUsed);
        } catch (Exception e) {
            row.markFailed(e.getMessage());
            log.error("[Match.async] failure id={} : {}", matchId, e.toString());
        }
    }

    // ── 헬퍼 ─────────────────────────────────────────────

    private JsonNode extractJson(String text) {
        try {
            int start = text.indexOf('{');
            int end = text.lastIndexOf('}');
            if (start < 0 || end < start) return null;
            return mapper.readTree(text.substring(start, end + 1));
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

    /** traits[] → "데이터 중심,신중형" 콤마 join. 최대 3개. */
    private String joinTraits(JsonNode n) {
        JsonNode arr = n.get("traits");
        if (arr == null || !arr.isArray() || arr.isEmpty()) return null;
        StringBuilder sb = new StringBuilder();
        int count = 0;
        for (JsonNode el : arr) {
            String s = el.asText(null);
            if (s == null || s.isBlank()) continue;
            if (sb.length() > 0) sb.append(',');
            sb.append(s.trim());
            if (++count >= 3) break;
        }
        return sb.length() == 0 ? null : sb.toString();
    }

    private String truncate(String s, int max) {
        if (s == null) return null;
        return s.length() <= max ? s : s.substring(0, max) + "...";
    }
}
