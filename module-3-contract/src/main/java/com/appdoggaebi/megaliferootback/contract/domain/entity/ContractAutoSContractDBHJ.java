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
@Table(name = "계약_자동차신계약_동부화재")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoSContractDBHJ.Id.class)
public class ContractAutoSContractDBHJ {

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

    @Column(name = "입력일자", length = 8)
    private String DateValue2;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "세부구분", length = 100)
    private String Category;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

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