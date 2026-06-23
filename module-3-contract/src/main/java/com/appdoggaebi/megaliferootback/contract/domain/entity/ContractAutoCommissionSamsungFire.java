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
@Table(name = "계약_자동차수수료_삼성화재")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoCommissionSamsungFire.Id.class)
public class ContractAutoCommissionSamsungFire {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "납회")
    private Integer colUnnamed;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "자보성과")
    private Long Performance;

    @Column(name = "책임보험료")
    private Long premiumAlt;

    @Column(name = "커미션계")
    private Long colUnnamed2;

    @Column(name = "금종", length = 10)
    private String colUnnamed3;

    @Column(name = "피보험자명", length = 80)
    private String insuredName;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "차종", length = 100)
    private String colUnnamed4;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종기일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "관련번호", length = 10)
    private String relatedNumber;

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
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String DateValue;
        private Long serialNumber;
    }
}