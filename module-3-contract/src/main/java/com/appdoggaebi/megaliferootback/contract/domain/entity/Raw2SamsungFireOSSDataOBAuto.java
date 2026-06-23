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
@Table(name = "RAW2_삼성화재_원수사자료_일반자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungFireOSSDataOBAuto.Id.class)
public class Raw2SamsungFireOSSDataOBAuto {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "비사업용")
    private Long businessAlt;

    @jakarta.persistence.Id
    @Column(name = "사업용")
    private Long business;

    @jakarta.persistence.Id
    @Column(name = "보험개시일", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입회차", length = 50)
    private String paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "합계P")
    private Long totalP;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 50)
    private String colUnnamed;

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
        private String closingDateValue;
        private String policyNumber;
        private String agentCode;
        private Long businessAlt;
        private Long business;
        private String insurance;
        private String paymentInstallment;
        private String paymentMethod;
        private String contractor;
        private Long totalP;
        private String colUnnamed;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}