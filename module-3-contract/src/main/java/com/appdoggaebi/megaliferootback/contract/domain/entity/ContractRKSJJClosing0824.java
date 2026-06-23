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
@Table(name = "계약_랭킹성적재마감_0824")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractRKSJJClosing0824.Id.class)
public class ContractRKSJJClosing0824 {

    @jakarta.persistence.Id
    @Column(name = "산출년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "계약건수", columnDefinition = "float")
    private Double contractCount;

    @Column(name = "MC", columnDefinition = "float")
    private Double mc;

    @Column(name = "NMC", columnDefinition = "float")
    private Double nmc;

    @Column(name = "월납P", columnDefinition = "float")
    private Double monthlyPremium;

    @Column(name = "비월납", columnDefinition = "float")
    private Double colUnnamed2;

    @Column(name = "일시납", columnDefinition = "float")
    private Double colUnnamed3;

    @Column(name = "환수성적", columnDefinition = "float")
    private Double refund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String employeeCode;
        private String insuranceCompanyCode;
    }
}