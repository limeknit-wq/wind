package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_STORECLASS_EVAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgSTORECLASSEval.Id.class)
public class OgSTORECLASSEval {

    @jakarta.persistence.Id
    @Column(name = "년도", length = 4)
    private String year;

    @jakarta.persistence.Id
    @Column(name = "분기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포명", length = 30)
    private String storeName;

    @Column(name = "재적1")
    private Long col1;

    @Column(name = "재적2")
    private Long col2;

    @Column(name = "재적3")
    private Long col3;

    @Column(name = "재적평균")
    private Long colUnnamed2;

    @Column(name = "유실적1")
    private Long Performance21;

    @Column(name = "유실적2")
    private Long Performance22;

    @Column(name = "유실적3")
    private Long Performance23;

    @Column(name = "유실적평균")
    private Long Performance2;

    @Column(name = "월납P1")
    private Long monthlyPremium1;

    @Column(name = "월납P2")
    private Long monthlyPremium2;

    @Column(name = "월납P3")
    private Long monthlyPremium3;

    @Column(name = "월납P평균")
    private Long monthlyPremium;

    @Column(name = "장기계약수수료1")
    private Long ContractCommission1;

    @Column(name = "장기계약수수료2")
    private Long ContractCommission2;

    @Column(name = "장기계약수수료3")
    private Long ContractCommission3;

    @Column(name = "장기계약수수료평균")
    private Long ContractCommission;

    @Column(name = "자동차수수료1")
    private Long autoCommission1;

    @Column(name = "자동차수수료2")
    private Long autoCommission2;

    @Column(name = "자동차수수료3")
    private Long autoCommission3;

    @Column(name = "자동차수수료평균")
    private Long autoCommission;

    @Column(name = "모집금액13회차1")
    private Long Amount13Installment1;

    @Column(name = "유지금액13회차1")
    private Long maintenanceAmount13Installment1;

    @Column(name = "유지율13회차1", precision = 10, scale = 4)
    private BigDecimal maintenanceRate13Installment1;

    @Column(name = "모집금액13회차2")
    private Long Amount13Installment2;

    @Column(name = "유지금액13회차2")
    private Long maintenanceAmount13Installment2;

    @Column(name = "유지율13회차2", precision = 10, scale = 4)
    private BigDecimal maintenanceRate13Installment2;

    @Column(name = "모집금액13회차3")
    private Long Amount13Installment3;

    @Column(name = "유지금액13회차3")
    private Long maintenanceAmount13Installment3;

    @Column(name = "유지율13회차3", precision = 10, scale = 4)
    private BigDecimal maintenanceRate13Installment3;

    @Column(name = "모집금액13회차3개월합산")
    private Long Amount13Installment32;

    @Column(name = "유지금액13회차3개월합산")
    private Long maintenanceAmount13Installment32;

    @Column(name = "합산유지율13회차3개월", precision = 10, scale = 4)
    private BigDecimal maintenanceRate13Installment3Alt;

    @Column(name = "신계약건수1")
    private Long newContractCount1;

    @Column(name = "신계약건수2")
    private Long newContractCount2;

    @Column(name = "신계약건수3")
    private Long newContractCount3;

    @Column(name = "신계약건수계")
    private Long newContractCount;

    @Column(name = "불판건수1")
    private Long Count1;

    @Column(name = "불판건수2")
    private Long Count2;

    @Column(name = "불판건수3")
    private Long Count3;

    @Column(name = "불판건수계")
    private Long Count;

    @Column(name = "불완전판매율", precision = 10, scale = 4)
    private BigDecimal imperfectSalesRate;

    @Column(name = "현지사등급", length = 10)
    private String BranchCodeGrade;

    @Column(name = "평가기준유실적")
    private Long evaluationCriteriaPerformance2;

    @Column(name = "평가기준월P")
    private Long evaluationCriteriaP;

    @Column(name = "평가기준수수료")
    private Long evaluationCriteriaCommission;

    @Column(name = "평가기준유지율", precision = 10, scale = 4)
    private BigDecimal evaluationCriteriaMaintenanceRate;

    @Column(name = "평가점수")
    private Integer evaluationScore;

    @Column(name = "목표달성여부", length = 1)
    private String targetYn;

    @Column(name = "평가등급", length = 10)
    private String Grade;

    @Column(name = "영업차월")
    private Integer colUnnamed3;

    @Column(name = "평가차월")
    private Integer colUnnamed4;

    @Column(name = "업적등급", length = 10)
    private String Grade2;

    @Column(name = "차월적용등급", length = 10)
    private String Grade3;

    @Column(name = "업적차월적용등급", length = 10)
    private String Grade4;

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
        private String year;
        private String colUnnamed;
        private String storeCode;
    }
}