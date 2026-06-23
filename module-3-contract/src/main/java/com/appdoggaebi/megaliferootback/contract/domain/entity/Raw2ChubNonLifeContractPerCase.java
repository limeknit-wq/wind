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
@Table(name = "RAW2_처브손보_계약건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ChubNonLifeContractPerCase.Id.class)
public class Raw2ChubNonLifeContractPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "청약일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "초회보험료")
    private Long firstPremium;

    @jakarta.persistence.Id
    @Column(name = "MMP")
    private Long mmp;

    @jakarta.persistence.Id
    @Column(name = "policyStartDate", length = 10)
    private String policyStartDate;

    @jakarta.persistence.Id
    @Column(name = "policyendDate", length = 10)
    private String policyendDate;

    @jakarta.persistence.Id
    @Column(name = "상태코드", length = 10)
    private String statusCode;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "payPremium")
    private Long payPremium;

    @jakarta.persistence.Id
    @Column(name = "수수료율", length = 10)
    private String commissionRate;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "형태", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "초회계속", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "수금", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "타입", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "paymentDate", length = 10)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "productCode", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "campaignNo", length = 20)
    private String campaignNo;

    @jakarta.persistence.Id
    @Column(name = "sponsorId", length = 10)
    private String sponsorId;

    @jakarta.persistence.Id
    @Column(name = "seNo", length = 10)
    private String seNo;

    @jakarta.persistence.Id
    @Column(name = "머리디안번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "종류", length = 10)
    private String kind;

    @jakarta.persistence.Id
    @Column(name = "환급사유", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "해당년월", length = 10)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "승인번호", length = 50)
    private String Number2;

    @jakarta.persistence.Id
    @Column(name = "승인일자", length = 10)
    private String approvalDate;

    @jakarta.persistence.Id
    @Column(name = "납입상태", length = 10)
    private String paymentStatus;

    @jakarta.persistence.Id
    @Column(name = "입력자", length = 10)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "자동갱신", length = 10)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "meridianPolicyNo", length = 20)
    private String meridianPolicyNo;

    @jakarta.persistence.Id
    @Column(name = "campaignKind", length = 20)
    private String campaignKind;

    @jakarta.persistence.Id
    @Column(name = "firstClassificationCode", length = 10)
    private String firstClassificationCode;

    @jakarta.persistence.Id
    @Column(name = "철회해지일자", length = 10)
    private String DateValue2;

    @jakarta.persistence.Id
    @Column(name = "총수수료율", length = 10)
    private String totalCommissionRate;

    @jakarta.persistence.Id
    @Column(name = "총수수료금액")
    private Long CommissionAmount;

    @jakarta.persistence.Id
    @Column(name = "상품", length = 20)
    private String product;

    @jakarta.persistence.Id
    @Column(name = "장기단기", length = 20)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "건수")
    private Integer count;

    @jakarta.persistence.Id
    @Column(name = "입금여부", length = 20)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "월환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "TM센터명", length = 100)
    private String tMName;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractDate;
        private String productName;
        private String policyNumber;
        private String DateValue;
        private String paymentMethod;
        private Long firstPremium;
        private Long mmp;
        private String policyStartDate;
        private String policyendDate;
        private String statusCode;
        private String status;
        private Long payPremium;
        private String commissionRate;
        private Long commission;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String colUnnamed4;
        private String paymentDate;
        private String productCode;
        private String campaignNo;
        private String sponsorId;
        private String seNo;
        private String Number;
        private String kind;
        private String colUnnamed5;
        private Integer installment;
        private String colUnnamed6;
        private String Number2;
        private String approvalDate;
        private String paymentStatus;
        private String colUnnamed7;
        private String colUnnamed8;
        private String meridianPolicyNo;
        private String campaignKind;
        private String firstClassificationCode;
        private String DateValue2;
        private String totalCommissionRate;
        private Long CommissionAmount;
        private String product;
        private String colUnnamed9;
        private Integer count;
        private String Yn;
        private Long ConvertedPremium;
        private String tMName;
        private String agentCode;
    }
}