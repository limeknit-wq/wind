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
@Table(name = "수수료지급_지점상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionPaymentSubBranchDetail.Id.class)
public class CommissionPaymentSubBranchDetail {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "원장수수료")
    private Long commissionAlt;

    @Column(name = "전월미환수잔액")
    private Long previousMonthUnrecoveredBalance;

    @Column(name = "생보정산성적")
    private Long Settlement;

    @Column(name = "손보정산성적")
    private Long Settlement2;

    @Column(name = "업적수수료_자동")
    private Long achievementCommission2;

    @Column(name = "업적수수료_수동")
    private Long Commission3;

    @Column(name = "유사수당_세금미공제")
    private Long TaxDeduction;

    @Column(name = "유사수당_세금공제")
    private Long TaxDeduction2;

    @Column(name = "현금시책_세금미공제")
    private Long TaxDeduction3;

    @Column(name = "현금시책_세금공제")
    private Long TaxDeduction4;

    @Column(name = "세전기타_자동")
    private Long Etc;

    @Column(name = "세전기타_수동")
    private Long Etc2;

    @Column(name = "수수료계")
    private Long commission;

    @Column(name = "과표계")
    private Long colUnnamed;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "차인지급액")
    private Long PaymentAmount;

    @Column(name = "세후기타_자동")
    private Long Etc3;

    @Column(name = "세후기타_수동")
    private Long Etc4;

    @Column(name = "세후경비_경리")
    private Long Accounting;

    @Column(name = "적립금")
    private Long accumulation;

    @Column(name = "수수료총액")
    private Long commission2;

    @Column(name = "기지급액")
    private Long PaymentAmount2;

    @Column(name = "실지급액")
    private Long actualPayment;

    @Column(name = "본사마감", length = 1)
    private String Closing;

    @Column(name = "비고", length = 1000)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "수기적립금")
    private Long accumulationAlt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
    }
}