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
 * FC 포인트 거래 원장 (테이블: FC_포인트_원장).
 *
 * 잔액 변경은 반드시 이 원장 INSERT 와 FcPointBalance UPDATE 가 한 트랜잭션 안에서 일어남.
 */
@Entity
@Table(name = "FC_포인트_원장")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcPointLedger {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "사원코드", nullable = false, length = 10)
    private String employeeCode;

    @Enumerated(EnumType.STRING)
    @Column(name = "구분", nullable = false, length = 20)
    private FcPointLedgerType type;

    /** 양수: 증가(충전/환불/조정+), 음수: 감소(사용/만료/조정-). */
    @Column(name = "금액", nullable = false)
    private Long amount;

    /** 거래 직후 잔액 (감사·디버깅용). */
    @Column(name = "잔액후", nullable = false)
    private Long balanceAfter;

    /** FC_결제.일련번호 — CHARGE / REFUND 일 때 매핑. */
    @Column(name = "결제일련번호")
    private Long paymentId;

    @Nationalized
    @Column(name = "메모", length = 200)
    private String memo;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    public static FcPointLedger of(String employeeCode, FcPointLedgerType type,
                                   long amount, long balanceAfter, Long paymentId, String memo) {
        FcPointLedger l = new FcPointLedger();
        l.employeeCode = employeeCode;
        l.type = type;
        l.amount = amount;
        l.balanceAfter = balanceAfter;
        l.paymentId = paymentId;
        l.memo = memo;
        l.registeredAt = LocalDateTime.now();
        return l;
    }
}
