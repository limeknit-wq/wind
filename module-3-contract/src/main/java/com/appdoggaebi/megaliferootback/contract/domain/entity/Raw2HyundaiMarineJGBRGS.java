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
@Table(name = "RAW2_현대해상_장기비례계속")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiMarineJGBRGS.Id.class)
public class Raw2HyundaiMarineJGBRGS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "개시일", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "취급자명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "대리점", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 100)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 50)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "처리구분명", length = 50)
    private String processingCategoryName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "피보험자명", length = 50)
    private String insuredName;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "환산")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "모집수당")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "수금수당")
    private Long colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "수당")
    private Long colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "수납방법", length = 50)
    private String collection;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "사업구분", length = 50)
    private String businessCategory;

    @jakarta.persistence.Id
    @Column(name = "감액", length = 50)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "특인", length = 50)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "가계성", length = 50)
    private String colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed11;

    @jakarta.persistence.Id
    @Column(name = "만기일자", length = 10)
    private String maturityDate;

    @jakarta.persistence.Id
    @Column(name = "집중관리계약여부", length = 50)
    private String ManagementContractYn;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String Name;
        private String colUnnamed4;
        private String Name2;
        private String productCode;
        private String productName;
        private String contractNumber;
        private String processingCategory;
        private String processingCategoryName;
        private String contractorName;
        private String insuredName;
        private Long Premium;
        private Long conversion;
        private Long colUnnamed5;
        private Long colUnnamed6;
        private Long colUnnamed7;
        private String collection;
        private String paymentCycle;
        private Integer installment;
        private String businessCategory;
        private String colUnnamed8;
        private String colUnnamed9;
        private String colUnnamed10;
        private String colUnnamed11;
        private String maturityDate;
        private String ManagementContractYn;
    }
}