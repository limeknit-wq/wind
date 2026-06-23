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
@Table(name = "지급_유지규정_사원율_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaymentMaintenanceRuleEmployeeRateMegaF.Id.class)
public class PaymentMaintenanceRuleEmployeeRateMegaF {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "센터코드", length = 10)
    private String centerCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "생보총지급율", precision = 10, scale = 3)
    private BigDecimal TotalPaymentRate;

    @Column(name = "생보지급율", precision = 10, scale = 3)
    private BigDecimal PaymentRate;

    @Column(name = "종신추가지급율", precision = 10, scale = 3)
    private BigDecimal PaymentRate2;

    @Column(name = "손보총지급율", precision = 10, scale = 3)
    private BigDecimal TotalPaymentRate2;

    @Column(name = "손보지급율", precision = 10, scale = 3)
    private BigDecimal PaymentRate3;

    @Column(name = "일반총지급율", precision = 10, scale = 3)
    private BigDecimal TotalPaymentRate3;

    @Column(name = "일반지급율", precision = 10, scale = 3)
    private BigDecimal PaymentRate4;

    @Column(name = "자동차총지급율", precision = 10, scale = 3)
    private BigDecimal autoTotalPaymentRate;

    @Column(name = "자동차지급율", precision = 10, scale = 3)
    private BigDecimal autoPaymentRate;

    @Column(name = "해촉지급율", precision = 10, scale = 3)
    private BigDecimal PaymentRate5;

    @Column(name = "유지가감율", precision = 10, scale = 3)
    private BigDecimal maintenanceRate;

    @Column(name = "해촉시지급관리자코드", length = 10)
    private String PaymentManagerCode;

    @Column(name = "해촉시관리자반영여부", length = 1)
    private String ManagerYn;

    @Column(name = "해촉자산출여부", length = 1)
    private String AssetYn;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String employeeCode;
    }
}