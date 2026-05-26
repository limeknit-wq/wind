package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * FC 결제 마스터 (테이블: FC_결제).
 *
 * 라이프사이클:
 * 1) prepare(): orderId 생성, status=READY, paymentKey/method/secret 없음
 * 2) 사용자가 토스 결제창에서 인증 완료 → 가맹점 successUrl 콜백
 * 3) confirm(): 토스 /v1/payments/confirm 호출 → status=DONE 또는 WAITING_FOR_DEPOSIT
 * 4) (가상계좌만) 웹훅 DEPOSIT_CALLBACK 수신 → status=DONE
 *
 * 보안 핵심:
 * - 요청금액(requestedAmount)을 prepare 시 저장 → confirm 시 사용자 amount 와 비교 (변조 방지)
 * - 본인 결제만 접근/취소 가능 (employeeCode 비교)
 * - secret 은 confirm 응답에만 한 번 나오므로 즉시 저장 (가상계좌 웹훅 검증용)
 */
@Entity
@Table(name = "FC_결제")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcPayment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    /** 토스 orderId — 가맹점 생성, 6~64자, 영숫자/-/_. 동일 키로 confirm 멱등 보장. */
    @Column(name = "주문번호", nullable = false, length = 64, unique = true)
    private String orderId;

    /** 토스 paymentKey — confirm 응답에서 받음. prepare 단계에선 null. */
    @Column(name = "결제키", length = 200)
    private String paymentKey;

    @Column(name = "사원코드", nullable = false, length = 10)
    private String employeeCode;

    @Enumerated(EnumType.STRING)
    @Column(name = "목적", nullable = false, length = 20)
    private FcPaymentPurpose purpose;

    @Enumerated(EnumType.STRING)
    @Column(name = "결제방식", length = 30)
    private FcPaymentMethod method;

    @Nationalized
    @Column(name = "주문명", nullable = false, length = 100)
    private String orderName;

    /** prepare 시 사용자가 요청한 금액. confirm 시 amount 와 비교 (변조 방지). */
    @Column(name = "요청금액", nullable = false)
    private Long requestedAmount;

    /** confirm 응답 totalAmount. */
    @Column(name = "승인금액")
    private Long approvedAmount;

    /** confirm 응답 balanceAmount (취소 가능 잔액). */
    @Column(name = "잔액")
    private Long balanceAmount;

    @Enumerated(EnumType.STRING)
    @Column(name = "상태", nullable = false, length = 30)
    private FcPaymentStatus status;

    /** 토스 Payment.secret — 가상계좌 웹훅 검증용. confirm 응답에만 노출됨. */
    @Column(name = "시크릿", length = 50)
    private String secret;

    @Column(name = "가상계좌_은행코드", length = 10)
    private String virtualBankCode;

    @Column(name = "가상계좌_계좌번호", length = 30)
    private String virtualAccountNumber;

    @Nationalized
    @Column(name = "가상계좌_입금자명", length = 100)
    private String virtualDepositorName;

    @Column(name = "가상계좌_입금기한")
    private LocalDateTime virtualDueDate;

    @Column(name = "실패코드", length = 50)
    private String failureCode;

    @Nationalized
    @Column(name = "실패메시지", length = 500)
    private String failureMessage;

    @Column(name = "요청일시", nullable = false)
    private LocalDateTime requestedAt;

    @Column(name = "승인일시")
    private LocalDateTime approvedAt;

    /** 토스 confirm 전체 응답 JSON (감사용). */
    @Nationalized
    @Column(name = "응답원본", columnDefinition = "NVARCHAR(MAX)")
    private String rawResponse;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    // ── 팩토리 ────────────────────────────────────────────────────────────

    /** prepare 단계 — orderId 생성 후 호출. */
    public static FcPayment prepare(String orderId, String employeeCode, FcPaymentPurpose purpose,
                                    String orderName, long requestedAmount) {
        FcPayment p = new FcPayment();
        p.orderId = orderId;
        p.employeeCode = employeeCode;
        p.purpose = purpose;
        p.orderName = orderName;
        p.requestedAmount = requestedAmount;
        p.status = FcPaymentStatus.READY;
        LocalDateTime now = LocalDateTime.now();
        p.requestedAt = now;
        p.registeredAt = now;
        p.modifiedAt = now;
        return p;
    }

    // ── 상태 전이 메서드 ──────────────────────────────────────────────────

    /** 토스 confirm 성공 — 즉시 결제 완료 (카드/간편결제/계좌이체). */
    public void markPaid(String paymentKey, FcPaymentMethod method, long approvedAmount, long balanceAmount,
                         String secret, LocalDateTime approvedAt, String rawResponse) {
        this.paymentKey = paymentKey;
        this.method = method;
        this.approvedAmount = approvedAmount;
        this.balanceAmount = balanceAmount;
        this.secret = secret;
        this.approvedAt = approvedAt;
        this.rawResponse = rawResponse;
        this.status = FcPaymentStatus.DONE;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 토스 confirm 성공 — 가상계좌 발급 (입금 대기). */
    public void markWaitingDeposit(String paymentKey, long approvedAmount, String secret,
                                   String bankCode, String accountNumber, String depositorName,
                                   LocalDateTime dueDate, String rawResponse) {
        this.paymentKey = paymentKey;
        this.method = FcPaymentMethod.VIRTUAL_ACCOUNT;
        this.approvedAmount = approvedAmount;
        this.balanceAmount = approvedAmount;
        this.secret = secret;
        this.virtualBankCode = bankCode;
        this.virtualAccountNumber = accountNumber;
        this.virtualDepositorName = depositorName;
        this.virtualDueDate = dueDate;
        this.rawResponse = rawResponse;
        this.status = FcPaymentStatus.WAITING_FOR_DEPOSIT;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 가상계좌 입금완료 (웹훅 DEPOSIT_CALLBACK status=DONE). */
    public void markDepositCompleted(LocalDateTime approvedAt) {
        this.status = FcPaymentStatus.DONE;
        this.approvedAt = approvedAt;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 결제 실패. */
    public void markFailed(String failureCode, String failureMessage) {
        this.status = FcPaymentStatus.FAILED;
        this.failureCode = failureCode;
        this.failureMessage = failureMessage;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 취소 처리. balanceAmount 가 0이면 CANCELED, 아니면 PARTIAL_CANCELED. */
    public void markCanceled(long newBalanceAmount) {
        this.balanceAmount = newBalanceAmount;
        this.status = newBalanceAmount <= 0 ? FcPaymentStatus.CANCELED : FcPaymentStatus.PARTIAL_CANCELED;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 만료 처리 (TTL 초과). */
    public void markExpired() {
        this.status = FcPaymentStatus.EXPIRED;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 토스 상태값으로 상태만 동기화 (웹훅 PAYMENT_STATUS_CHANGED 용). */
    public void syncStatus(FcPaymentStatus newStatus) {
        if (newStatus == null) return;
        this.status = newStatus;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 본인 결제 여부. */
    public boolean isOwnedBy(String employeeCode) {
        return this.employeeCode != null && this.employeeCode.equals(employeeCode);
    }
}
