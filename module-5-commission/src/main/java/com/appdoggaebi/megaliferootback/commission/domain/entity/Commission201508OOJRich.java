package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "수수료_201508월이전_리치")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Commission201508OOJRich.Id.class)
public class Commission201508OOJRich {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 6)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "메가사번", length = 255)
    private String mega;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "환수")
    private Long refund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private String insuranceCompanyCode;
        private String insuranceCompany;
        private String policyNumber;
        private String colUnnamed;
        private String mega;
        private Long commission;
        private Long refund;
    }
}