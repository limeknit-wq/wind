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
@Table(name = "RAW2_흥국화재_장기")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukFireJG.Id.class)
public class Raw2HeungkukFireJG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "모집")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약관리")
    private Long contractManagement;

    @jakarta.persistence.Id
    @Column(name = "실손계약관리")
    private Long contractManagementAlt;

    @jakarta.persistence.Id
    @Column(name = "고객관리")
    private Long customerManagement;

    @jakarta.persistence.Id
    @Column(name = "유지보수")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "선급성과종판")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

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
    @Column(name = "태아모집")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "태아계약관리")
    private Long ContractManagement2;

    @jakarta.persistence.Id
    @Column(name = "태아구분", length = 1)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "수수료회차")
    private Integer commissionInstallment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String agent;
        private Long colUnnamed;
        private Long contractManagement;
        private Long contractManagementAlt;
        private Long customerManagement;
        private Long maintenance;
        private Long Performance;
        private String contractStatus;
        private String contractDate;
        private Long installment;
        private String colUnnamed2;
        private String contractorName;
        private Long Premium;
        private Long modifiedPremium;
        private String DateValue;
        private String productName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
        private Long colUnnamed3;
        private Long ContractManagement2;
        private String Category;
        private Integer commissionInstallment;
    }
}