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
@Table(name = "RAW2_IBK연금_환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2IbkPensionRefund.Id.class)
public class Raw2IbkPensionRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원번호", length = 50)
    private String recruitEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "수금사원번호", length = 50)
    private String collectionEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "영업보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "모집판매수수료")
    private Long SalesCommission;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "운영수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "성과판매촉진수수료")
    private Long performanceSalesCommission;

    @jakarta.persistence.Id
    @Column(name = "신계약관리수수료")
    private Long ContractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "환수수수료합")
    private Long refundCommission;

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
        private String recruitEmployeeNumber;
        private String collectionEmployeeNumber;
        private String contractDate;
        private String productName;
        private String contractorName;
        private String contractStatus;
        private Long colUnnamed;
        private Long Premium;
        private Long SalesCommission;
        private Long maintenanceCommission;
        private Long Commission;
        private Long performanceSalesCommission;
        private Long ContractManagementCommission;
        private Long refundCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}