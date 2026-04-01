package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_MDRT_Racing")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionMdrtRacing.Id.class)
public class PromotionMdrtRacing {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "MMC_MET")
    private Long mmcMet;

    @Column(name = "MMC_PB")
    private Long mmcPb;

    @Column(name = "MMC_타생보")
    private Long mMC;

    @Column(name = "MMC_TOTAL")
    private Long mmcTotal;

    @Column(name = "FYC_MET")
    private Long fycMet;

    @Column(name = "FYC_타생보")
    private Long fYC;

    @Column(name = "FYC_타손보")
    private Long fYC2;

    @Column(name = "FYC_TOTAL")
    private Long fycTotal;

    @Column(name = "FYP_MET")
    private Long fypMet;

    @Column(name = "FYP_타생보")
    private Long fYP;

    @Column(name = "FYP_타손보")
    private Long fYP2;

    @Column(name = "FYP_TOTAL")
    private Long fypTotal;

    @Column(name = "AGI_실지급액")
    private Long aGI_ActualPayment;

    @Column(name = "AGI_구수당")
    private Long aGI;

    @Column(name = "AGI_수수료")
    private Long aGI_Commission;

    @Column(name = "AGI_TOTAL")
    private Long agiTotal;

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
        private String standardYear;
        private String performanceMonth;
        private String employeeCode;
    }
}