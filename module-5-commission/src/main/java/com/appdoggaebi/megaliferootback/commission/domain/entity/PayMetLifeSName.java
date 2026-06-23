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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_메트라이프생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMetLifeSName.Id.class)
public class PayMetLifeSName {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "항목구분코드", length = 10)
    private String itemCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "항목코드", length = 10)
    private String itemCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @Column(name = "계약관리자", length = 20)
    private String contractManager;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "금액", precision = 22, scale = 4)
    private BigDecimal amount;

    @Column(name = "지급율", precision = 10, scale = 4)
    private BigDecimal paymentRate;

    @Column(name = "FP금액", precision = 22, scale = 4)
    private BigDecimal fPAmount;

    @Column(name = "FP지급율", precision = 10, scale = 4)
    private BigDecimal fPPaymentRate;

    @Column(name = "FP기준금액", precision = 22, scale = 4)
    private BigDecimal fPStandardAmount;

    @Column(name = "FP기준지급율", precision = 10, scale = 4)
    private BigDecimal fPStandardPaymentRate;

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
        private String performanceMonth;
        private String storeCode;
        private String itemCategoryCode;
        private String itemCode;
        private Long serialNumber;
        private String policyNumber;
        private Integer installment;
    }
}