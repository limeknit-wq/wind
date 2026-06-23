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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_수기입력계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractSGORContract.Id.class)
public class ContractSGORContract {

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "보험사구분", length = 10)
    private String insuranceCompanyType;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "본인계약여부", length = 1)
    private String ContractYn;

    @Column(name = "보험사1차년환산")
    private Long insuranceCompany1Conversion;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "모집자구분", length = 2)
    private String recruiterType;

    @Column(name = "쉐어율", precision = 5, scale = 2)
    private BigDecimal Rate;

    @Column(name = "합계보험료")
    private Long totalPremium;

    @Column(name = "MIP")
    private Long mip;

    @Column(name = "MC")
    private Long mc;

    @Column(name = "조정율", precision = 10, scale = 4)
    private BigDecimal adjustmentRate;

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
        private String contractDate;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String recruitEmployeeCode;
    }
}