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
@Table(name = "RAW2_흥국생명_당월기계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HeungkukLifeCurrentMonthGContract.Id.class)
public class Raw2HeungkukLifeCurrentMonthGContract {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수금사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "당월계약관리수수료")
    private Long currentMonthContractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "당월환수계약관리수수료")
    private Long currentMonthRefundContractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "탑클래스인센티브")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "낸회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "월납환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "초년도환산P_초회")
    private Long YearConversionP;

    @jakarta.persistence.Id
    @Column(name = "최종월분", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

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
    @Column(name = "유지관리INC")
    private Long maintenanceManagementINC;

    @jakarta.persistence.Id
    @Column(name = "유지관리INC환수")
    private Long maintenanceManagementINCRefund;

    @jakarta.persistence.Id
    @Column(name = "장기제휴인세티브")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "장기제휴INC환수")
    private Long INCRefund;

    @jakarta.persistence.Id
    @Column(name = "전략상품우대")
    private Long strategicProduct;

    @jakarta.persistence.Id
    @Column(name = "전략상품우대환수")
    private Long strategicProductRefund;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "장기INC")
    private Long INC;

    @jakarta.persistence.Id
    @Column(name = "장기INC환수")
    private Long INCRefund2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String colUnnamed;
        private String colUnnamed2;
        private String contractorName;
        private Long currentMonthContractManagementCommission;
        private Long currentMonthRefundContractManagementCommission;
        private Long colUnnamed3;
        private String contractStatus;
        private String contractDate;
        private Long Installment;
        private String paymentCycle;
        private Long ConvertedPremium;
        private Long YearConversionP;
        private String colUnnamed4;
        private Long totalPremium;
        private String productName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
        private Long maintenanceManagementINC;
        private Long maintenanceManagementINCRefund;
        private Long colUnnamed5;
        private Long INCRefund;
        private Long strategicProduct;
        private Long strategicProductRefund;
        private String insuranceType;
        private Long INC;
        private Long INCRefund2;
    }
}