package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "RMS_리스크관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RmsRiskManagement.Id.class)
public class RmsRiskManagement {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 80)
    private String employeeName;

    @Column(name = "직책", length = 50)
    private String colUnnamed;

    @Column(name = "본부", length = 100)
    private String headquartersCode;

    @Column(name = "지사", length = 100)
    private String branchCode;

    @Column(name = "지점", length = 100)
    private String subBranchCode;

    @Column(name = "입사일자", length = 8)
    private String joinDate;

    @Column(name = "입사차월")
    private Integer colUnnamed2;

    @Column(name = "보증금액")
    private Long guaranteeAmount;

    @Column(name = "선지급한도")
    private Long advancePayment;

    @Column(name = "당월신계약_월초P")
    private Long currentMonthContract_P;

    @Column(name = "당월신계약_건수")
    private Long currentMonthContract_Count;

    @Column(name = "종신보험점유율_월초P")
    private Long InsuranceRate_P;

    @Column(name = "종신보험점유율_월초율", precision = 18, scale = 1)
    private BigDecimal InsuranceRate_Rate;

    @Column(name = "종신보험점유율_건수")
    private Long InsuranceRate_Count;

    @Column(name = "종신보험점유율_건수율", precision = 18, scale = 1)
    private BigDecimal InsuranceRate_CountRate;

    @Column(name = "말일자계약_월초P")
    private Long DateValueContract_P;

    @Column(name = "말일자계약_월초율", precision = 18, scale = 1)
    private BigDecimal DateValueContract_Rate;

    @Column(name = "말일자계약_건수")
    private Long DateValueContract_Count;

    @Column(name = "말일자계약_건수율", precision = 18, scale = 1)
    private BigDecimal DateValueContract_CountRate;

    @Column(name = "말일자종신_월초P")
    private Long DateValue_P;

    @Column(name = "말일자종신_건수")
    private Long DateValue_Count;

    @Column(name = "기지급수수료_5")
    private Long PaidCommission_5;

    @Column(name = "기지급수수료_4")
    private Long PaidCommission_4;

    @Column(name = "기지급수수료_3")
    private Long PaidCommission_3;

    @Column(name = "기지급수수료_2")
    private Long PaidCommission_2;

    @Column(name = "기지급수수료_1")
    private Long PaidCommission_1;

    @Column(name = "직전3개월평균")
    private Long col3;

    @Column(name = "당월예상수수료")
    private Long currentMonthCommission;

    @Column(name = "수수료상승율")
    private Long commissionRate;

    @Column(name = "수수료급등", length = 10)
    private String commission;

    @Column(name = "누계선지급")
    private Long advancePaymentAlt;

    @Column(name = "한도초과액")
    private Long colUnnamed3;

    @Column(name = "누계적립금")
    private Long Accumulation;

    @Column(name = "증액보증여부", length = 10)
    private String GuaranteeYn;

    @Column(name = "증액요청금액")
    private Long Amount;

    @Column(name = "한도초과시적립율")
    private Long AccumulationRate;

    @Column(name = "당월적립액")
    private Long currentMonthAccumulation;

    @Column(name = "당월지급예상액")
    private Long currentMonthPayment;

    @Column(name = "RISK등급", length = 10)
    private String rISKGrade;

    @Column(name = "가중치_종신점유율", length = 10)
    private String Rate;

    @Column(name = "가중치_말일자점유율", length = 10)
    private String DateValueRate;

    @Column(name = "가중치_말일자종신", length = 10)
    private String DateValue;

    @Column(name = "가중치_증액요청금액", length = 10)
    private String Amount2;

    @Column(name = "가중치_수수료급등", length = 10)
    private String commissionAlt;

    @Column(name = "가중치_합계", length = 10)
    private String Total;

    @Column(name = "가중치_장기근속우대", length = 10)
    private String colUnnamed4;

    @Column(name = "가중치_유대적용등급", length = 10)
    private String Grade;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "유지수수료_직전3개월평균")
    private Long maintenanceCommission_3;

    @Column(name = "유지수수료_3")
    private Long maintenanceCommission_32;

    @Column(name = "유지수수료_2")
    private Long maintenanceCommission_2;

    @Column(name = "유지수수료_1")
    private Long maintenanceCommission_1;

    @Column(name = "비고", length = 200)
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
        private String baseMonth;
        private String employeeCode;
    }
}