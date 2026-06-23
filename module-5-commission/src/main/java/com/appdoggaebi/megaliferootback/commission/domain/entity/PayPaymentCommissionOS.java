package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_지급수수료_인사")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionOS.Id.class)
public class PayPaymentCommissionOS {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @Column(name = "예상금액")
    private Long Amount;

    @Column(name = "확정금액")
    private Long Amount2;

    @Column(name = "대상여부", length = 1)
    private String Yn;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "관리자코드", length = 10)
    private String managerCode;

    @Column(name = "관리자승인일자", length = 8)
    private String managerApprovalDate;

    @Column(name = "관리자취소일자", length = 8)
    private String managerDateValue;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String employeeCode;
        private String commissionCode;
    }
}