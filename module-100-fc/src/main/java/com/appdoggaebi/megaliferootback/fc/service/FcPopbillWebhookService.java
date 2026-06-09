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

        Integer sendState = pickInt(payload, "sendState", "SendState", "SEND_STATE", "state");
        Integer sendResult = pickInt(payload, "sendResult", "SendResult", "SEND_RESULT", "result");
        Integer pageCnt = pickInt(payload, "sendPageCnt", "SendPageCnt", "SEND_PAGE_CNT");

        log.info("[popbill-webhook] receiptNum={} state={} result={} pages={}",
                receiptNum, sendState, sendResult, pageCnt);

        if (sendState == null) {
            log.warn("[popbill-webhook] sendState 없음 — payload={}", payload);
            return;
        }

        switch (sendState) {
            case 2 -> {
                if (sendResult != null && sendResult == 1) {
                    claim.markSuccess(pageCnt);
                } else {
                    claim.markFailed("팝빌 전송실패 (sendResult=" + sendResult + ")");
                }
            }
            case 3 -> claim.markFailed("팝빌 전송실패 (sendState=3)");
            default -> {
                // 0/1 → 대기/전송중. 이미 markSending 상태이므로 무시.
            }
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
