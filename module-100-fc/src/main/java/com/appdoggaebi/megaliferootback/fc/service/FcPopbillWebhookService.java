package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.config.FcPopbillProperties;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaim;
import com.appdoggaebi.megaliferootback.fc.repository.FcFaxClaimQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

/**
 * 팝빌 webhook 콜백 처리 — 팩스 전송 결과 수신.
 *
 * <p>인증: {@code X-API-Key} 헤더가 `fc.popbill.webhook-key` 와 일치해야 함.
 *
 * <p>페이로드 핵심 필드:
 * <ul>
 *   <li>receiptNum — 우리 시스템의 {@code FC_팩스전송이력.외부전송ID}</li>
 *   <li>sendState — 0/1=대기·전송중, 2=전송완료, 3=실패</li>
 *   <li>sendResult — 1=성공, 그 외=실패</li>
 *   <li>sendPageCnt — 발송된 페이지 수</li>
 * </ul>
 *
 * <p>필드명 대소문자가 팝빌 환경별로 다를 수 있어 case-insensitive 로 흡수.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcPopbillWebhookService {

    private final FcFaxClaimQdslRepository faxClaimRepository;
    private final FcPopbillProperties props;

    /**
     * webhook 인증 검증. 키 불일치 → 401.
     */
    public void verifyApiKey(String apiKeyHeader) {
        String expected = props.getWebhookKey();
        if (expected == null || expected.isBlank()) {
            log.warn("[popbill-webhook] webhook-key 미설정 — 호출 거부");
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "webhook 키 미설정");
        }
        if (apiKeyHeader == null || !expected.equals(apiKeyHeader)) {
            log.warn("[popbill-webhook] API KEY 불일치 — 401");
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "API KEY 불일치");
        }
    }

    /**
     * 팝빌 콜백 페이로드 처리 — 해당 row 찾아 상태 갱신.
     * 행이 없거나 페이로드 불완전이어도 webhook 은 200 으로 응답 (팝빌이 재시도 안 함).
     *
     * <p>실제 팝빌 webhook payload (검증된 구조):
     * <pre>
     * {
     *   "receiptNum": "...",
     *   "eventType": "RESULT",      // 결과 확정 이벤트
     *   "result": 100,              // 100=정상, 그 외=실패 (200=통화중, 300=응답없음 등)
     *   "successPageCnt": 1,        // 성공 페이지 수
     *   "failPageCnt": 0,           // 실패 페이지 수
     *   "sendPageCnt": 1,           // 송신 페이지 수
     *   "state": 3,                 // webhook 단계 (결과 확정 시 3) — 실패 의미 X
     *   "resultDT": "20260609190659"
     * }
     * </pre>
     *
     * <p>판정 기준: 성공 = `failPageCnt == 0` AND `successPageCnt > 0` (또는 result==100).
     * RESULT 이벤트가 아니면 (TRANSMIT 등 중간 이벤트) 그냥 무시 — markSending 유지.
     */
    @Transactional
    public void handleFaxResult(Map<String, Object> payload) {
        String receiptNum = pickString(payload, "receiptNum", "ReceiptNum", "RECEIPT_NUM");
        if (receiptNum == null || receiptNum.isBlank()) {
            log.warn("[popbill-webhook] receiptNum 없음 — payload={}", payload);
            return;
        }
        FcFaxClaim claim = faxClaimRepository.findByExternalIdSystem(receiptNum).orElse(null);
        if (claim == null) {
            log.warn("[popbill-webhook] FC_팩스전송이력 row 없음 receiptNum={}", receiptNum);
            return;
        }

        String eventType = pickString(payload, "eventType", "EventType", "EVENT_TYPE");
        Integer result = pickInt(payload, "result", "Result", "RESULT");
        Integer successPageCnt = pickInt(payload, "successPageCnt", "SuccessPageCnt", "SUCCESS_PAGE_CNT");
        Integer failPageCnt = pickInt(payload, "failPageCnt", "FailPageCnt", "FAIL_PAGE_CNT");
        Integer sendPageCnt = pickInt(payload, "sendPageCnt", "SendPageCnt", "SEND_PAGE_CNT");

        log.info("[popbill-webhook] receiptNum={} eventType={} result={} success={} fail={} sent={}",
                receiptNum, eventType, result, successPageCnt, failPageCnt, sendPageCnt);

        // 결과 확정 이벤트(RESULT) 만 상태 갱신. 그 외 이벤트는 중간 진행 신호 — 무시.
        if (eventType == null || !"RESULT".equalsIgnoreCase(eventType)) {
            log.info("[popbill-webhook] 중간 이벤트 무시 (eventType={})", eventType);
            return;
        }

        // 성공 판정: 실패 페이지 0 AND 성공 페이지 > 0  (또는 result == 100)
        int successCnt = successPageCnt == null ? 0 : successPageCnt;
        int failCnt = failPageCnt == null ? 0 : failPageCnt;
        boolean ok = (failCnt == 0 && successCnt > 0) || (result != null && result == 100);

        if (ok) {
            // 페이지 수는 sendPageCnt 우선, 없으면 successPageCnt
            int pages = sendPageCnt != null ? sendPageCnt : successCnt;
            claim.markSuccess(pages);
        } else {
            String reason = "팝빌 전송실패 (result=" + result + ", success=" + successCnt + ", fail=" + failCnt + ")";
            claim.markFailed(reason);
        }
        faxClaimRepository.save(claim);
    }

    private static String pickString(Map<String, Object> map, String... keys) {
        for (String k : keys) {
            Object v = map.get(k);
            if (v != null) return v.toString();
        }
        return null;
    }

    private static Integer pickInt(Map<String, Object> map, String... keys) {
        for (String k : keys) {
            Object v = map.get(k);
            if (v == null) continue;
            if (v instanceof Number n) return n.intValue();
            try { return Integer.parseInt(v.toString()); } catch (NumberFormatException ignored) { return null; }
        }
        return null;
    }
}
