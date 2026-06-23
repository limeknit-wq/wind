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
@Table(name = "계약_유지율_보험사별_0824")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaintenanceRateInsuranceCompanyBy0824.Id.class)
public class ContractMaintenanceRateInsuranceCompanyBy0824 {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "환수성적", columnDefinition = "float")
    private Double refund;

    @jakarta.persistence.Id
    @Column(name = "본인계약제외환수성적", columnDefinition = "float")
    private Double ContractRefund;

    @Column(name = "산출년월", length = 34)
    private String colUnnamed;

    @Column(name = "신계약건수", columnDefinition = "float")
    private Double newContractCount;

    @Column(name = "보험료", columnDefinition = "float")
    private Double premium;

    @Column(name = "초회환산P", columnDefinition = "float")
    private Double ConversionP;

    @Column(name = "보험사성적", columnDefinition = "float")
    private Double insuranceCompany;

    @Column(name = "MC", columnDefinition = "float")
    private Double mc;

    @Column(name = "본인계약MC", columnDefinition = "float")
    private Double ContractMC;

    @Column(name = "부활성적", columnDefinition = "float")
    private Double colUnnamed2;

    @Column(name = "본인계약부활성적", columnDefinition = "float")
    private Double Contract;

    @Column(name = "NMC", columnDefinition = "float")
    private Double nmc;

    @Column(name = "본인계약제외NMC", columnDefinition = "float")
    private Double ContractNMC;

    @Column(name = "성적이월NMC", columnDefinition = "float")
    private Double NMC;

    @Column(name = "본인계약NMC", columnDefinition = "float")
    private Double ContractNMC2;

    @Column(name = "마감후청약철회성적", columnDefinition = "float")
    private Double closing;

    @Column(name = "본인계약환수성적", columnDefinition = "float")
    private Double ContractRefund2;

    @Column(name = "자동차", columnDefinition = "float")
    private Double auto;

    @Column(name = "일반", columnDefinition = "float")
    private Double colUnnamed3;

    @Column(name = "응당6모집고", columnDefinition = "float")
    private Double col6;

    @Column(name = "응당6유지고", columnDefinition = "float")
    private Double col6Maintenance;

    @Column(name = "응당6유지율", columnDefinition = "float")
    private Double col6MaintenanceRate;

    @Column(name = "확정13모집", columnDefinition = "float")
    private Double col13;

    @Column(name = "확정13유지", columnDefinition = "float")
    private Double col13Maintenance;

    @Column(name = "확정13유지율", columnDefinition = "float")
    private Double col13MaintenanceRate;

    @Column(name = "확정25모집", columnDefinition = "float")
    private Double col25;

    @Column(name = "확정25유지", columnDefinition = "float")
    private Double col25Maintenance;

    @Column(name = "확정25유지율", columnDefinition = "float")
    private Double col25MaintenanceRate;

    @Column(name = "모집13", columnDefinition = "float")
    private Double col132;

    @Column(name = "유지13", columnDefinition = "float")
    private Double maintenance13;

    @Column(name = "유지율13", columnDefinition = "float")
    private Double maintenanceRate13;

    @Column(name = "모집25", columnDefinition = "float")
    private Double col252;

    @Column(name = "유지25", columnDefinition = "float")
    private Double maintenance25;

    @Column(name = "유지율25", columnDefinition = "float")
    private Double maintenanceRate25;

    @Column(name = "모집37", columnDefinition = "float")
    private Double col37;

    @Column(name = "유지37", columnDefinition = "float")
    private Double maintenance37;

    @Column(name = "유지율37", columnDefinition = "float")
    private Double maintenanceRate37;

    @Column(name = "모집49", columnDefinition = "float")
    private Double col49;

    @Column(name = "유지49", columnDefinition = "float")
    private Double maintenance49;

    @Column(name = "유지율49", columnDefinition = "float")
    private Double maintenanceRate49;

    @Column(name = "모집61", columnDefinition = "float")
    private Double col61;

    @Column(name = "유지61", columnDefinition = "float")
    private Double maintenance61;

    @Column(name = "유지율61", columnDefinition = "float")
    private Double maintenanceRate61;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String insuranceCompanyCode;
        private Double refund;
        private Double ContractRefund;
    }
}