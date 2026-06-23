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
@Table(name = "RAW2_DB손보_수금정정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbNonLifeSGJJ.Id.class)
public class Raw2DbNonLifeSGJJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "월납환산회차")
    private Long ConversionInstallment;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "저축성유지수수료")
    private Long MaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "청약일", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed2;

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
        private String recruiter;
        private String contractor;
        private Long ConversionInstallment;
        private Long Premium;
        private Long modifiedPremium;
        private Long MaintenanceCommission;
        private Long collectionCommission;
        private String colUnnamed;
        private String colUnnamed2;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}