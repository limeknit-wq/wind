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
@Table(name = "계약_자동차신계약_롯데손보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoSContractLotteNonLife.Id.class)
public class ContractAutoSContractLotteNonLife {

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

    @Column(name = "취급자코드", length = 20)
    private String Code;

    @Column(name = "보종명", length = 100)
    private String insuranceTypeName;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종기일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "주민번호", length = 15)
    private String residentNumber;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "처리구분", length = 50)
    private String processingCategory;

    @Column(name = "당사보험료_주")
    private Long Premium;

    @Column(name = "수납실적_부")
    private Long collectionPerformance2;

    @Column(name = "수당합계")
    private Long Total;

    @Column(name = "수입실적")
    private Long Performance2;

    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @Column(name = "군분류", length = 10)
    private String Classification;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "물건", length = 30)
    private String colUnnamed;

    @Column(name = "공동인수여부", length = 50)
    private String Yn;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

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