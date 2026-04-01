package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_Daily_인정계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionWDailyOJContract.Id.class)
public class PromotionWDailyOJContract {

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 10)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "월납P")
    private Long monthlyPremium;

    @Column(name = "집계일자")
    private LocalDateTime summaryDateValue;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String recruitEmployeeCode;
        private String contractDate;
        private String insuranceCompany;
        private String policyNumber;
    }
}