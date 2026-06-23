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
@Table(name = "RAW2_동양생명_부활환산초회")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeBHConversionChH.Id.class)
public class Raw2DongyangLifeBHConversionChH {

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
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "최종횟수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "환산초회")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "최종월도", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "Ga선지급부활수수료")
    private Long gaAdvancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "부활환산초회")
    private Long conversionAlt;

    @jakarta.persistence.Id
    @Column(name = "GA전환부활수수료")
    private Long gACommission;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "월기")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "Ga차년도선지급부활수수료")
    private Long gaYearAdvancePaymentCommission;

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
        private String subBranchCode;
        private String productName;
        private Long colUnnamed;
        private String contract;
        private Long conversion;
        private String colUnnamed2;
        private Long gaAdvancePaymentCommission;
        private Long conversionAlt;
        private Long gACommission;
        private Long performanceCommission;
        private Long Commission;
        private Long colUnnamed3;
        private Long gaYearAdvancePaymentCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}