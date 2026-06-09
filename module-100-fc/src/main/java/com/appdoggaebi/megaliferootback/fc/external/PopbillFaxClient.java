package com.appdoggaebi.megaliferootback.fc.external;

import com.appdoggaebi.megaliferootback.fc.config.FcPopbillProperties;
import com.popbill.api.FaxService;
import com.popbill.api.FaxUploadFile;
import com.popbill.api.PopbillException;
import com.popbill.api.fax.FaxResult;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.io.ByteArrayInputStream;

/**
 * 팝빌(Popbill) 팩스 발송 클라이언트 — `kr.co.linkhub:popbill-sdk` 기반.
 *
 * <p>호출자(`FcFaxClaimService`) 는 이 클라이언트만 의존. SDK 의존을 격리하여
 * 키 미설정/네트워크 실패 시 명확한 예외만 던지고 호출자는 그대로 `markFailed` 처리.
 *
 * <p>상태 매핑 (Popbill `FaxResult.sendState`):
 * <ul>
 *   <li>0 → PENDING (전송 대기)</li>
 *   <li>1 → PENDING (전송중)</li>
 *   <li>2 → SUCCESS or FAILED (sendResult==1 성공, 그 외 실패)</li>
 *   <li>3 → FAILED (전송실패)</li>
 * </ul>
 */
@Component
public class PopbillFaxClient {

    private static final Logger log = LoggerFactory.getLogger(PopbillFaxClient.class);

    private final FaxService faxService;
    private final FcPopbillProperties props;

    public PopbillFaxClient(FaxService faxService, FcPopbillProperties props) {
        this.faxService = faxService;
        this.props = props;
    }

    /**
     * 팩스 발송 요청. 즉시 receiptNum(접수번호) 반환, 실제 전송은 팝빌에서 비동기 처리.
     *
     * @param senderNum     발신팩스번호 (팝빌 등록 + 본 시스템 본인 소유 풀에 있어야 함, 호출자가 검증)
     * @param recipientName 수신자명
     * @param recipientFax  수신팩스번호 (숫자만 또는 하이픈 포함)
     * @param pdfBytes      보낼 PDF 바이트
     * @param fileName      팝빌 측 파일명 (확장자 .pdf 필요)
     * @return 외부 접수번호 (receiptNum)
     */
    public String send(String senderNum, String recipientName, String recipientFax, byte[] pdfBytes, String fileName) {
        ensureConfigured();
        if (pdfBytes == null || pdfBytes.length == 0) {
            throw new IllegalArgumentException("팩스 발송 PDF 가 비어있습니다.");
        }
        String sNum = digitsOnly(senderNum);
        if (sNum.isBlank()) {
            throw new IllegalArgumentException("발신번호가 비어있습니다.");
        }
        String corpNum = digitsOnly(props.getCorpNum());
        String receiverNum = digitsOnly(recipientFax);

        FaxUploadFile upload = new FaxUploadFile();
        upload.fileName = (fileName == null || fileName.isBlank()) ? "claim.pdf" : fileName;
        upload.fileData = new ByteArrayInputStream(pdfBytes);

        // Popbill SDK 의 단일 수신자 6-arg sendFAXBinary 는 SenderName 을 받지 않음.
        // 발신자명은 팝빌 포털 측 기본값 또는 빈 값으로 처리됨 — 송신 화면 표시는 SenderNum 위주.
        try {
            String receiptNum = faxService.sendFAXBinary(
                    corpNum, sNum,
                    receiverNum, recipientName,
                    upload, /* ReserveDT */ null
            );
            log.info("[PopbillFax] sent — receiptNum={} sender={} receiver={}({}) size={}KB",
                    receiptNum, mask(sNum), recipientName, mask(receiverNum), pdfBytes.length / 1024);
            return receiptNum;
        } catch (PopbillException e) {
            log.warn("[PopbillFax] send 실패 code={} msg={}", e.getCode(), e.getMessage());
            throw new RuntimeException("팝빌 발송 실패: " + e.getMessage() + " (code=" + e.getCode() + ")", e);
        }
    }

    /**
     * 발신번호가 팝빌 측에 사용 가능 상태로 등록되어 있는지 확인.
     * 본 시스템 발신번호 등록 시 (DB INSERT 전) 호출.
     *
     * @return 팝빌 확인 결과 — true 면 사용 가능
     * @throws RuntimeException 팝빌 호출 실패 (네트워크 / 권한 / 미등록 등)
     */
    public boolean checkSenderNumber(String senderNum) {
        ensureConfigured();
        String sNum = digitsOnly(senderNum);
        if (sNum.isBlank()) return false;
        try {
            com.popbill.api.Response r = faxService.checkSenderNumber(digitsOnly(props.getCorpNum()), sNum);
            // Popbill Response.code: 1 → 사용 가능 (성공)
            return r != null && r.getCode() == 1L;
        } catch (PopbillException e) {
            // 팝빌 측 미등록인 경우도 PopbillException 으로 전달됨.
            log.info("[PopbillFax] checkSenderNumber={} code={} msg={}",
                    mask(sNum), e.getCode(), e.getMessage());
            return false;
        }
    }

    /**
     * 팝빌 포털 발신번호 관리 페이지 팝업 URL 생성.
     * 새 창에서 열면 사용자가 본인 인증을 거쳐 발신번호 등록/관리 가능.
     *
     * <p>userId 는 팝빌에 사전 등록된 회원 아이디(`fc.popbill.user-id`).
     * 각 FC 의 사번이 아닌 메가라이프 공통 회원 ID — 발신번호 본인 격리는
     * 우리 DB(FC_팩스_발신번호)에서 별도로 처리.
     */
    public String getSenderManagementUrl() {
        ensureConfigured();
        String uid = props.getUserId();
        if (uid == null || uid.isBlank()) {
            throw new IllegalStateException("팝빌 회원 아이디(fc.popbill.user-id) 미설정");
        }
        try {
            return faxService.getSenderNumberMgtURL(digitsOnly(props.getCorpNum()), uid);
        } catch (PopbillException e) {
            log.warn("[PopbillFax] getSenderManagementUrl 실패 code={} msg={}", e.getCode(), e.getMessage());
            throw new RuntimeException("팝빌 관리 URL 생성 실패: " + e.getMessage() + " (code=" + e.getCode() + ")", e);
        }
    }

    /**
     * 발송 결과 조회. Popbill 은 비동기 발송이므로 polling 필요.
     */
    public Status getResult(String receiptNum) {
        ensureConfigured();
        if (receiptNum == null || receiptNum.isBlank()) return Status.FAILED;
        try {
            FaxResult[] results = faxService.getFaxResult(digitsOnly(props.getCorpNum()), receiptNum);
            if (results == null || results.length == 0) return Status.PENDING;

            // 단일 수신자 시나리오만 사용 — 첫 번째 결과만 본다
            FaxResult r = results[0];
            Integer state = r.getSendState();
            Integer sendResult = r.getSendResult();
            if (state == null) return Status.PENDING;
            return switch (state) {
                case 0, 1 -> Status.PENDING;          // 대기 / 전송중
                case 2 -> (sendResult != null && sendResult == 1) ? Status.SUCCESS : Status.FAILED;
                case 3 -> Status.FAILED;
                default -> Status.PENDING;
            };
        } catch (PopbillException e) {
            log.warn("[PopbillFax] getResult 실패 code={} msg={}", e.getCode(), e.getMessage());
            return Status.PENDING;  // 일시 오류는 다음 polling 에 재확인
        }
    }

    public enum Status {
        /** 전송 대기/진행 중 */
        PENDING,
        /** 전송 성공 */
        SUCCESS,
        /** 전송 실패 */
        FAILED,
    }

    private void ensureConfigured() {
        if (isBlank(props.getLinkId()) || isBlank(props.getSecretKey()) || isBlank(props.getCorpNum())) {
            throw new IllegalStateException(
                    "팝빌 키 미설정 — fc.popbill.{link-id, secret-key, corp-num} 3종 확인 필요"
            );
        }
    }

    private static boolean isBlank(String s) { return s == null || s.isBlank(); }

    private static String digitsOnly(String s) {
        if (s == null) return "";
        return s.replaceAll("\\D", "");
    }

    private static String mask(String num) {
        if (num == null || num.length() < 4) return "****";
        return num.substring(0, num.length() - 4) + "****";
    }
}
