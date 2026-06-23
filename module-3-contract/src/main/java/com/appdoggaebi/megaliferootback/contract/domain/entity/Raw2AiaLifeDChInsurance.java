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
@Table(name = "RAW2_AIA생명_단체보험")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AiaLifeDChInsurance.Id.class)
public class Raw2AiaLifeDChInsurance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "SubMP코드", length = 50)
    private String subMPCode;

    @jakarta.persistence.Id
    @Column(name = "SubMP", length = 50)
    private String subMP;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "청약일", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "응당월", length = 10)
    private String CurrentMonth;

    @jakarta.persistence.Id
    @Column(name = "입금보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "금액")
    private Long amount;

    @jakarta.persistence.Id
    @Column(name = "이관지급율", length = 5)
    private String PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "주계약상품군", length = 50)
    private String ContractProductGroup;

    @jakarta.persistence.Id
    @Column(name = "지급유무", length = 50)
    private String payment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String subMPCode;
        private String subMP;
        private String policyNumber;
        private String productName;
        private String contractorName;
        private String status;
        private String paymentCycle;
        private String colUnnamed;
        private String contract;
        private String CurrentMonth;
        private Long Premium;
        private Long amount;
        private String PaymentRate;
        private String ContractProductGroup;
        private String payment;
    }
}