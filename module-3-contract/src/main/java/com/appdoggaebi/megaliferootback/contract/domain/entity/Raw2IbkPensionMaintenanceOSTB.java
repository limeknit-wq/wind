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
@Table(name = "RAW2_IBK연금_유지인센티브")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2IbkPensionMaintenanceOSTB.Id.class)
public class Raw2IbkPensionMaintenanceOSTB {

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
    @Column(name = "영업보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "건별지원금액")
    private Long perCaseAmount;

    @jakarta.persistence.Id
    @Column(name = "시책명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "마감구분", length = 50)
    private String closingType;

    @jakarta.persistence.Id
    @Column(name = "채널", length = 100)
    private String channel;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 100)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "적요", length = 500)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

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
        private Long Premium;
        private Long perCaseAmount;
        private String Name;
        private String closingType;
        private String channel;
        private String businessUnitCode;
        private String colUnnamed;
        private Integer installment;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}