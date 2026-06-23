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
@Table(name = "RAW2_롯데손보_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LotteNonLifeAuto.Id.class)
public class Raw2LotteNonLifeAuto {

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
    @Column(name = "기본수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "지역군", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "신계약수정보험료")
    private Long ContractModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "수납일", length = 10)
    private String collection;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 50)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "수금방법", length = 50)
    private String collectionMethod;

    @jakarta.persistence.Id
    @Column(name = "고위험", length = 50)
    private String colUnnamed2;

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
        private String contractNumber;
        private String agent;
        private Long Commission;
        private Long collectionCommission;
        private String colUnnamed;
        private String status;
        private String insurance;
        private Long installment;
        private String paymentMethod;
        private Long premium;
        private Long ContractModifiedPremium;
        private String collection;
        private String productName;
        private String contractorName;
        private String vehicleNumber;
        private String processingCategory;
        private String collectionMethod;
        private String colUnnamed2;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}