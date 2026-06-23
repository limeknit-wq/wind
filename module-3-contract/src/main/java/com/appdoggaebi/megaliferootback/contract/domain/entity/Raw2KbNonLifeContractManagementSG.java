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
@Table(name = "RAW2_KB손보_계약관리수금")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbNonLifeContractManagementSG.Id.class)
public class Raw2KbNonLifeContractManagementSG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "비례")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "유지관리")
    private Long maintenanceManagement;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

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

    @jakarta.persistence.Id
    @Column(name = "태아월납보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "태아일시납보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "태아월납수정P")
    private Long P;

    @jakarta.persistence.Id
    @Column(name = "태아일시납수정P")
    private Long P2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String agent;
        private Long colUnnamed;
        private Long maintenanceManagement;
        private String insurance;
        private Long installment;
        private String colUnnamed2;
        private Long StandardPremium;
        private String productName;
        private String contractor;
        private Long convertedPremium;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
        private Long Premium;
        private Long Premium2;
        private Long P;
        private Long P2;
    }
}