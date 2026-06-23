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
@Table(name = "RAW2_메리츠화재_장기")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MeritzFireJG.Id.class)
public class Raw2MeritzFireJG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "최초모집인", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "신계약수정보험료")
    private Long ContractModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "모집수당")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "유지수당")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "저축유지수당")
    private Long maintenanceAlt;

    @jakarta.persistence.Id
    @Column(name = "수금수당")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "정산수정보험료")
    private Long settlementModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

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
        private String colUnnamed;
        private String Code;
        private Long ContractModifiedPremium;
        private Long colUnnamed2;
        private Long maintenance;
        private Long maintenanceAlt;
        private Long colUnnamed3;
        private String insurance;
        private Long colUnnamed4;
        private String paymentMethod;
        private Long Premium;
        private Long settlementModifiedPremium;
        private String DateValue;
        private String contractor;
        private Long modifiedPremium;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}