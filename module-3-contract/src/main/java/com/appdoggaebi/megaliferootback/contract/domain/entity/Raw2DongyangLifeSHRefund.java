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
@Table(name = "RAW2_동양생명_승환환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeSHRefund.Id.class)
public class Raw2DongyangLifeSHRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "환수사번", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "환수지점코드", length = 50)
    private String refundSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "최종회수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납방")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월초")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "환산")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "최종월도")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "환수환산")
    private Long refundConversion;

    @jakarta.persistence.Id
    @Column(name = "환수수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund2;

    @jakarta.persistence.Id
    @Column(name = "수금사원", length = 20)
    private String collectionEmployee;

    @jakarta.persistence.Id
    @Column(name = "GA전환수당환수")
    private Long gARefundRefund;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료")
    private Long Commission;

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
        private String refund;
        private String refundSubBranchCode;
        private String contractStatus;
        private String productCode;
        private Long colUnnamed;
        private String contract;
        private Long colUnnamed2;
        private Long colUnnamed3;
        private Long conversion;
        private Long colUnnamed4;
        private Long refundConversion;
        private Long refundCommission;
        private String category;
        private String refund2;
        private String collectionEmployee;
        private Long gARefundRefund;
        private Long performanceCommission;
        private Long Commission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}