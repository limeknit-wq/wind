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
@Table(name = "RAW2_KB손보_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbNonLifeAuto.Id.class)
public class Raw2KbNonLifeAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인유자격", length = 50)
    private String agentQualification;

    @jakarta.persistence.Id
    @Column(name = "자보성과")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "비례")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수수료계")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @jakarta.persistence.Id
    @Column(name = "입금일", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "종합코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "인수유형", length = 50)
    private String Type;

    @jakarta.persistence.Id
    @Column(name = "한도정산")
    private Long Settlement;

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
        private String agentQualification;
        private Long Performance;
        private Long colUnnamed;
        private Long commission;
        private String insurance;
        private Long installment;
        private String colUnnamed2;
        private Long StandardPremium;
        private String colUnnamed3;
        private String productName;
        private String contractor;
        private String vehicleNumber;
        private String Code;
        private String Type;
        private Long Settlement;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}