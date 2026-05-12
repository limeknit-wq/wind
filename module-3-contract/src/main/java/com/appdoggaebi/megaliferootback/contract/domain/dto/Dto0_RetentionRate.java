package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyBy;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyByGOContract;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import lombok.Data;

@Data
public class Dto0_RetentionRate {

    private String calculationMonth;
    private String insuranceCompanyCode;
    private String recruitEmployeeCode;

    // 확정 개월별 모집고/유지고/유지율
    private Double col2;
    private Double col2_Maintenance;
    private Double col2_MaintenanceRate;
    private Double col4;
    private Double col4_Maintenance;
    private Double col4_MaintenanceRate;
    private Double col7;
    private Double col7_Maintenance;
    private Double col7_MaintenanceRate;
    private Double col13;
    private Double col13_Maintenance;
    private Double col13_MaintenanceRate;
    private Double col14;
    private Double col14_Maintenance;
    private Double col14_MaintenanceRate;
    private Double col18;
    private Double col18_Maintenance;
    private Double col18_MaintenanceRate;
    private Double col19;
    private Double col19_Maintenance;
    private Double col19_MaintenanceRate;
    private Double col24;
    private Double col24_Maintenance;
    private Double col24_MaintenanceRate;
    private Double col25;
    private Double col25_Maintenance;
    private Double col25_MaintenanceRate;
    private Double col36;
    private Double col36_Maintenance;
    private Double col36_MaintenanceRate;

    // 누적 유지율
    private Double col2_6;
    private Double col2_6_Maintenance;
    private Double col2_6_MaintenanceRate;
    private Double col2_13;
    private Double col2_13_Maintenance;
    private Double col2_13_MaintenanceRate;
    private Double col2_19;
    private Double col2_19_Maintenance;
    private Double col2_19_MaintenanceRate;
    private Double col2_25;
    private Double col2_25_Maintenance;
    private Double col2_25_MaintenanceRate;
    private Double col2_36;
    private Double col2_36_Maintenance;
    private Double col2_36_MaintenanceRate;

    // enrichment
    private String insuranceCompanyName;
    private String recruitEmployeeName;
    private String positionName;
    private String hireDate;
    private String resignDate;
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;

    public Dto0_RetentionRate(ContractMaintenanceRate03InsuranceCompanyBy entity) {
        this.calculationMonth = entity.getColUnnamed();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.col2 = entity.getCol2();
        this.col2_Maintenance = entity.getCol2_Maintenance();
        this.col2_MaintenanceRate = entity.getCol2_MaintenanceRate();
        this.col4 = entity.getCol4();
        this.col4_Maintenance = entity.getCol4_Maintenance();
        this.col4_MaintenanceRate = entity.getCol4_MaintenanceRate();
        this.col7 = entity.getCol7();
        this.col7_Maintenance = entity.getCol7_Maintenance();
        this.col7_MaintenanceRate = entity.getCol7_MaintenanceRate();
        this.col13 = entity.getCol13();
        this.col13_Maintenance = entity.getCol13_Maintenance();
        this.col13_MaintenanceRate = entity.getCol13_MaintenanceRate();
        this.col14 = entity.getCol14();
        this.col14_Maintenance = entity.getCol14_Maintenance();
        this.col14_MaintenanceRate = entity.getCol14_MaintenanceRate();
        this.col18 = entity.getCol18();
        this.col18_Maintenance = entity.getCol18_Maintenance();
        this.col18_MaintenanceRate = entity.getCol18_MaintenanceRate();
        this.col19 = entity.getCol19();
        this.col19_Maintenance = entity.getCol19_Maintenance();
        this.col19_MaintenanceRate = entity.getCol19_MaintenanceRate();
        this.col24 = entity.getCol24();
        this.col24_Maintenance = entity.getCol24_Maintenance();
        this.col24_MaintenanceRate = entity.getCol24_MaintenanceRate();
        this.col25 = entity.getCol25();
        this.col25_Maintenance = entity.getCol25_Maintenance();
        this.col25_MaintenanceRate = entity.getCol25_MaintenanceRate();
        this.col36 = entity.getCol36();
        this.col36_Maintenance = entity.getCol36_Maintenance();
        this.col36_MaintenanceRate = entity.getCol36_MaintenanceRate();
        this.col2_6 = entity.getCol2_6();
        this.col2_6_Maintenance = entity.getCol2_6_Maintenance();
        this.col2_6_MaintenanceRate = entity.getCol2_6_MaintenanceRate();
        this.col2_13 = entity.getCol2_13();
        this.col2_13_Maintenance = entity.getCol2_13_Maintenance();
        this.col2_13_MaintenanceRate = entity.getCol2_13_MaintenanceRate();
        this.col2_19 = entity.getCol2_19();
        this.col2_19_Maintenance = entity.getCol2_19_Maintenance();
        this.col2_19_MaintenanceRate = entity.getCol2_19_MaintenanceRate();
        this.col2_25 = entity.getCol2_25();
        this.col2_25_Maintenance = entity.getCol2_25_Maintenance();
        this.col2_25_MaintenanceRate = entity.getCol2_25_MaintenanceRate();
        this.col2_36 = entity.getCol2_36();
        this.col2_36_Maintenance = entity.getCol2_36_Maintenance();
        this.col2_36_MaintenanceRate = entity.getCol2_36_MaintenanceRate();
    }

    @Data
    public static class Term {
        private String calculationMonth;
        private String contractStartDate;
        private String contractEndDate;
        private String maintenanceRateType;
        private Integer maintenanceInstallment;

        public Term(ContractMaintenanceRateTypeByContractGG entity) {
            this.calculationMonth = entity.getColUnnamed();
            this.contractStartDate = entity.getContractStartDate();
            this.contractEndDate = entity.getContractEndDate();
            this.maintenanceRateType = entity.getMaintenanceRateType();
            this.maintenanceInstallment = entity.getMaintenanceInstallment();
        }
    }

    public Dto0_RetentionRate(ContractMaintenanceRate03InsuranceCompanyByGOContract entity) {
        this.calculationMonth = entity.getColUnnamed();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.col2 = entity.getCol2();
        this.col2_Maintenance = entity.getCol2_Maintenance();
        this.col2_MaintenanceRate = entity.getCol2_MaintenanceRate();
        this.col4 = entity.getCol4();
        this.col4_Maintenance = entity.getCol4_Maintenance();
        this.col4_MaintenanceRate = entity.getCol4_MaintenanceRate();
        this.col7 = entity.getCol7();
        this.col7_Maintenance = entity.getCol7_Maintenance();
        this.col7_MaintenanceRate = entity.getCol7_MaintenanceRate();
        this.col13 = entity.getCol13();
        this.col13_Maintenance = entity.getCol13_Maintenance();
        this.col13_MaintenanceRate = entity.getCol13_MaintenanceRate();
        this.col14 = entity.getCol14();
        this.col14_Maintenance = entity.getCol14_Maintenance();
        this.col14_MaintenanceRate = entity.getCol14_MaintenanceRate();
        this.col18 = entity.getCol18();
        this.col18_Maintenance = entity.getCol18_Maintenance();
        this.col18_MaintenanceRate = entity.getCol18_MaintenanceRate();
        this.col19 = entity.getCol19();
        this.col19_Maintenance = entity.getCol19_Maintenance();
        this.col19_MaintenanceRate = entity.getCol19_MaintenanceRate();
        this.col24 = entity.getCol24();
        this.col24_Maintenance = entity.getCol24_Maintenance();
        this.col24_MaintenanceRate = entity.getCol24_MaintenanceRate();
        this.col25 = entity.getCol25();
        this.col25_Maintenance = entity.getCol25_Maintenance();
        this.col25_MaintenanceRate = entity.getCol25_MaintenanceRate();
        this.col36 = entity.getCol36();
        this.col36_Maintenance = entity.getCol36_Maintenance();
        this.col36_MaintenanceRate = entity.getCol36_MaintenanceRate();
        this.col2_6 = entity.getCol2_6();
        this.col2_6_Maintenance = entity.getCol2_6_Maintenance();
        this.col2_6_MaintenanceRate = entity.getCol2_6_MaintenanceRate();
        this.col2_13 = entity.getCol2_13();
        this.col2_13_Maintenance = entity.getCol2_13_Maintenance();
        this.col2_13_MaintenanceRate = entity.getCol2_13_MaintenanceRate();
        this.col2_19 = entity.getCol2_19();
        this.col2_19_Maintenance = entity.getCol2_19_Maintenance();
        this.col2_19_MaintenanceRate = entity.getCol2_19_MaintenanceRate();
        this.col2_25 = entity.getCol2_25();
        this.col2_25_Maintenance = entity.getCol2_25_Maintenance();
        this.col2_25_MaintenanceRate = entity.getCol2_25_MaintenanceRate();
        this.col2_36 = entity.getCol2_36();
        this.col2_36_Maintenance = entity.getCol2_36_Maintenance();
        this.col2_36_MaintenanceRate = entity.getCol2_36_MaintenanceRate();
    }
}
