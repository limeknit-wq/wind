package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "RAW_지급_동양생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawPaymentDongyangLife.Id.class)
public class RawPaymentDongyangLife {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지급항목", length = 10)
    private String paymentItem;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "사용인코드", length = 15)
    private String agentCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "보험사계약상태", length = 50)
    private String insuranceCompanyContractStatus;

    @Column(name = "보험사계약상세상태", length = 50)
    private String insuranceCompanyContractDetailStatus;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "초년도환산보험료")
    private Long YearConvertedPremium;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "원계약청약일자", length = 8)
    private String ContractDateValue;

    @Column(name = "옵션1_금액")
    private Long col1_Amount;

    @Column(name = "옵션2_금액")
    private Long col2_Amount;

    @Column(name = "옵션3_금액")
    private Long col3_Amount;

    @Column(name = "옵션1_문자", length = 50)
    private String col1_Sms;

    @Column(name = "옵션2_문자", length = 50)
    private String col2_Sms;

    @Column(name = "옵션3_문자", length = 50)
    private String col3_Sms;

    @Column(name = "자료구분", length = 20)
    private String dataCategory;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String paymentItem;
        private Long seq;
    }
}