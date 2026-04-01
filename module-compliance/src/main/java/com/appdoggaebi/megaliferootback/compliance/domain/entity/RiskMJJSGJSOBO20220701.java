package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_모집자수금자상이_백업20220701")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskMJJSGJSOBO20220701.Id.class)
public class RiskMJJSGJSOBO20220701 {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "관련사원코드", length = 8)
    private String relatedEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "상품명", length = 150)
    private String productName;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String relatedEmployeeCode;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String registerEmployeeCode;
    }
}