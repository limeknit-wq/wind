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
@Table(name = "RAW_ING생명_성과효율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawIngLifePerformanceHRate.Id.class)
public class RawIngLifePerformanceHRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "원장마감년월", length = 10)
    private String ClosingMonth;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "수수료구분", length = 30)
    private String commissionType;

    @Column(name = "대리점코드", length = 10)
    private String Code;

    @Column(name = "대리점명", length = 50)
    private String Name;

    @Column(name = "모집지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "모집지점", length = 50)
    private String SubBranchCode2;

    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @Column(name = "수금지점", length = 50)
    private String SubBranchCode3;

    @Column(name = "모집FC코드", length = 20)
    private String FCCode;

    @Column(name = "모집FC", length = 30)
    private String FC;

    @Column(name = "수금FC코드", length = 20)
    private String FCCode2;

    @Column(name = "수금FC", length = 30)
    private String FC2;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약상태코드", length = 5)
    private String contractStatusCode;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "NBCMIP")
    private Long nbcmip;

    @Column(name = "NBCANP")
    private Long nbcanp;

    @Column(name = "CBCMIP")
    private Long cbcmip;

    @Column(name = "CBCANP")
    private Long cbcanp;

    @Column(name = "환산율", precision = 10, scale = 4)
    private BigDecimal conversionRate;

    @Column(name = "유지율27차월", precision = 10, scale = 4)
    private BigDecimal maintenanceRate27;

    @Column(name = "유지율213차월", precision = 10, scale = 4)
    private BigDecimal maintenanceRate213;

    @Column(name = "지급률", precision = 10, scale = 4)
    private BigDecimal payment;

    @Column(name = "유지가감률", precision = 10, scale = 4)
    private BigDecimal maintenance;

    @Column(name = "지급유지가감률", precision = 10, scale = 4)
    private BigDecimal paymentMaintenance;

    @Column(name = "성과효율수수료")
    private Long performanceRateCommission;

    @Column(name = "운영수수료지급률", precision = 10, scale = 4)
    private BigDecimal CommissionPayment;

    @Column(name = "운영수수료")
    private Long Commission;

    @Column(name = "파트너십보너스지급률", precision = 10, scale = 4)
    private BigDecimal paymentAlt;

    @Column(name = "파트너십보너스")
    private Long colUnnamed;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}