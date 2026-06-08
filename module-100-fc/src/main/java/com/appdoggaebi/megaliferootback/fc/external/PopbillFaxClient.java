package com.appdoggaebi.megaliferootback.fc.external;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/**
 * 팝빌(Popbill) 팩스 발송 클라이언트.
 *
 * 현재는 stub — 사용자가 LinkID/SecretKey/사업자번호/발신번호 전달하면
 * popbill-java SDK 의존성 추가 후 실제 구현으로 교체.
 *
 * 인터페이스 형태:
 *  - send(corpNum, senderNum, recipientName, recipientFax, pdfBytes) -> receiptNum
 *  - getResult(corpNum, receiptNum) -> SendStatus
 *
 * 호출자(FcFaxClaimService) 는 이 클라이언트만 의존하므로 구현 교체 시 영향 없음.
 */
@Component
public class PopbillFaxClient {

    private static final Logger log = LoggerFactory.getLogger(PopbillFaxClient.class);

    /**
     * 팩스 발송 요청. 즉시 receiptNum 반환, 실제 전송은 팝빌에서 비동기 처리.
     *
     * @return 외부 전송 ID (receiptNum)
     * @throws RuntimeException 키 미설정 또는 팝빌 API 호출 실패
     */
    public String send(String recipientName, String recipientFax, byte[] pdfBytes, String fileName) {
        log.warn("[PopbillFax] STUB — 실제 발송 미구현. recipient={} fax={} pdfBytes={}B fileName={}",
                recipientName, recipientFax, pdfBytes == null ? 0 : pdfBytes.length, fileName);
        throw new IllegalStateException(
                "팝빌 키 미설정 — secrets-fc.yml 에 fc.popbill.link-id / secret-key / corp-num / sender-num 추가 후 활성화 필요"
        );
    }

    public Status getResult(String receiptNum) {
        log.warn("[PopbillFax] STUB — getResult({})", receiptNum);
        return Status.PENDING;
    }

    public enum Status {
        /** 전송 대기/진행 중 */
        PENDING,
        /** 전송 성공 */
        SUCCESS,
        /** 전송 실패 */
        FAILED,
    }
}
