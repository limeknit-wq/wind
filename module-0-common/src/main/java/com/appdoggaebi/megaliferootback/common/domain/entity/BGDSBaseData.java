package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "분급대상_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BGDSBaseData.Id.class)
public class BGDSBaseData {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "분급처리시작년월", length = 6)
    private String Processing;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 30)
    private String employeeName;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "수수료총액")
    private Long commission;

    @Column(name = "분급대상여부", length = 1)
    private String installmentPaymentYn;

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
    }
}