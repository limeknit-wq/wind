package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험사별_입보_이행보증대체보험가입")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceCompanyByOBOHGuaranteeDChInsuranceGO.Id.class)
public class InsuranceCompanyByOBOHGuaranteeDChInsuranceGO {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "가입일자", length = 8)
    private String DateValue;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "실납입보험료")
    private Long actualPaidPremium;

    @Column(name = "납입횟수")
    private Integer colUnnamed;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed2;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상태", length = 20)
    private String status;

    @Column(name = "최종납입보험료")
    private Long PaidPremium;

    @Column(name = "예상해약환급금")
    private Long colUnnamed3;

    @Column(name = "예상해약환급율", precision = 5, scale = 2)
    private BigDecimal Rate;

    @Column(name = "만기일", length = 8)
    private String colUnnamed4;

    @Column(name = "비고", length = 1000)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private String DateValue;
    }
}