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

@Entity
@Table(name = "RAW2_KB손보_FYC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbNonLifeFYC.Id.class)
public class Raw2KbNonLifeFYC {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "유지관리수수료")
    private Long maintenanceManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "FYC지급액")
    private Long fYCPaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "FYC환수부활")
    private Long fYCRefundRevival;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "월납회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "초년도수정P")
    private Long YearP;

    @jakarta.persistence.Id
    @Column(name = "보험종목", length = 50)
    private String insurance2;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private Long maintenanceManagementCommission;
        private Long fYCPaymentAmount;
        private Long fYCRefundRevival;
        private String insurance;
        private Long Installment;
        private String colUnnamed;
        private Long premium;
        private Long YearP;
        private String insurance2;
        private String contractorName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}