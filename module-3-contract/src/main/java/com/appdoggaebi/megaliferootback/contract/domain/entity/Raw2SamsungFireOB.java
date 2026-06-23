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
@Table(name = "RAW2_삼성화재_일반")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungFireOB.Id.class)
public class Raw2SamsungFireOB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "커미션계")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "평가실적")
    private Long Performance2;

    @jakarta.persistence.Id
    @Column(name = "입력일", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "납회")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "납입보험료")
    private Long paidPremium;

    @jakarta.persistence.Id
    @Column(name = "평가성적")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "일반성과", length = 50)
    private String Performance;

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
        private String agentCode;
        private Long colUnnamed;
        private Long Performance2;
        private String colUnnamed2;
        private Long colUnnamed3;
        private String paymentMethod;
        private String contractor;
        private String vehicleNumber;
        private Long paidPremium;
        private Long colUnnamed4;
        private String colUnnamed5;
        private String productName;
        private String contractDate;
        private String Performance;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}