package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyBy;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyByGOContract;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import lombok.Data;

@Data
public class Dto0_RetentionRate {

    private String calculationMonth;             // Entity.colUnnamed (계약_유지율_03_보험사별.산출년월 / 계약_유지율_03_보험사별_고액계약.산출년월)
    private String insuranceCompanyCode;         // Entity.insuranceCompanyCode (계약_유지율_03_보험사별.보험사코드)
    private String recruitEmployeeCode;          // Entity.recruitEmployeeCode (계약_유지율_03_보험사별.모집사원코드)

    // 확정 개월별 모집고/유지고/유지율
    private Double col2;                         // Entity.col2 (계약_유지율_03_보험사별.확정2_모집고)
    private Double col2_Maintenance;             // Entity.col2_Maintenance (계약_유지율_03_보험사별.확정2_유지고)
    private Double col2_MaintenanceRate;          // Entity.col2_MaintenanceRate (계약_유지율_03_보험사별.확정2_유지율)
    private Double col4;                         // Entity.col4 (계약_유지율_03_보험사별.확정4_모집고)
    private Double col4_Maintenance;             // Entity.col4_Maintenance (계약_유지율_03_보험사별.확정4_유지고)
    private Double col4_MaintenanceRate;          // Entity.col4_MaintenanceRate (계약_유지율_03_보험사별.확정4_유지율)
    private Double col7;                         // Entity.col7 (계약_유지율_03_보험사별.확정7_모집고)
    private Double col7_Maintenance;             // Entity.col7_Maintenance (계약_유지율_03_보험사별.확정7_유지고)
    private Double col7_MaintenanceRate;          // Entity.col7_MaintenanceRate (계약_유지율_03_보험사별.확정7_유지율)
    private Double col13;                        // Entity.col13 (계약_유지율_03_보험사별.확정13_모집고)
    private Double col13_Maintenance;            // Entity.col13_Maintenance (계약_유지율_03_보험사별.확정13_유지고)
    private Double col13_MaintenanceRate;         // Entity.col13_MaintenanceRate (계약_유지율_03_보험사별.확정13_유지율)
    private Double col14;                        // Entity.col14 (계약_유지율_03_보험사별.확정14_모집고)
    private Double col14_Maintenance;            // Entity.col14_Maintenance (계약_유지율_03_보험사별.확정14_유지고)
    private Double col14_MaintenanceRate;         // Entity.col14_MaintenanceRate (계약_유지율_03_보험사별.확정14_유지율)
    private Double col18;                        // Entity.col18 (계약_유지율_03_보험사별.확정18_모집고)
    private Double col18_Maintenance;            // Entity.col18_Maintenance (계약_유지율_03_보험사별.확정18_유지고)
    private Double col18_MaintenanceRate;         // Entity.col18_MaintenanceRate (계약_유지율_03_보험사별.확정18_유지율)
    private Double col19;                        // Entity.col19 (계약_유지율_03_보험사별.확정19_모집고)
    private Double col19_Maintenance;            // Entity.col19_Maintenance (계약_유지율_03_보험사별.확정19_유지고)
    private Double col19_MaintenanceRate;         // Entity.col19_MaintenanceRate (계약_유지율_03_보험사별.확정19_유지율)
    private Double col24;                        // Entity.col24 (계약_유지율_03_보험사별.확정24_모집고)
    private Double col24_Maintenance;            // Entity.col24_Maintenance (계약_유지율_03_보험사별.확정24_유지고)
    private Double col24_MaintenanceRate;         // Entity.col24_MaintenanceRate (계약_유지율_03_보험사별.확정24_유지율)
    private Double col25;                        // Entity.col25 (계약_유지율_03_보험사별.확정25_모집고)
    private Double col25_Maintenance;            // Entity.col25_Maintenance (계약_유지율_03_보험사별.확정25_유지고)
    private Double col25_MaintenanceRate;         // Entity.col25_MaintenanceRate (계약_유지율_03_보험사별.확정25_유지율)
    private Double col36;                        // Entity.col36 (계약_유지율_03_보험사별.확정36_모집고)
    private Double col36_Maintenance;            // Entity.col36_Maintenance (계약_유지율_03_보험사별.확정36_유지고)
    private Double col36_MaintenanceRate;         // Entity.col36_MaintenanceRate (계약_유지율_03_보험사별.확정36_유지율)

    // 누적 유지율
    private Double col2_6;                       // Entity.col2_6 (계약_유지율_03_보험사별.확정2_6_모집고)
    private Double col2_6_Maintenance;           // Entity.col2_6_Maintenance (계약_유지율_03_보험사별.확정2_6_유지고)
    private Double col2_6_MaintenanceRate;        // Entity.col2_6_MaintenanceRate (계약_유지율_03_보험사별.확정2_6_유지율)
    private Double col2_13;                      // Entity.col2_13 (계약_유지율_03_보험사별.확정2_13_모집고)
    private Double col2_13_Maintenance;          // Entity.col2_13_Maintenance (계약_유지율_03_보험사별.확정2_13_유지고)
    private Double col2_13_MaintenanceRate;       // Entity.col2_13_MaintenanceRate (계약_유지율_03_보험사별.확정2_13_유지율)
    private Double col2_19;                      // Entity.col2_19 (계약_유지율_03_보험사별.확정2_19_모집고)
    private Double col2_19_Maintenance;          // Entity.col2_19_Maintenance (계약_유지율_03_보험사별.확정2_19_유지고)
    private Double col2_19_MaintenanceRate;       // Entity.col2_19_MaintenanceRate (계약_유지율_03_보험사별.확정2_19_유지율)
    private Double col2_25;                      // Entity.col2_25 (계약_유지율_03_보험사별.확정2_25_모집고)
    private Double col2_25_Maintenance;          // Entity.col2_25_Maintenance (계약_유지율_03_보험사별.확정2_25_유지고)
    private Double col2_25_MaintenanceRate;       // Entity.col2_25_MaintenanceRate (계약_유지율_03_보험사별.확정2_25_유지율)
    private Double col2_36;                      // Entity.col2_36 (계약_유지율_03_보험사별.확정2_36_모집고)
    private Double col2_36_Maintenance;          // Entity.col2_36_Maintenance (계약_유지율_03_보험사별.확정2_36_유지고)
    private Double col2_36_MaintenanceRate;       // Entity.col2_36_MaintenanceRate (계약_유지율_03_보험사별.확정2_36_유지율)

    private String insuranceCompanyName;         // 보험사명 | SY_HRCODE
    private String recruitEmployeeName;          // 사원명 | Employee.employeeName
    private String positionName;                 // 직급 | SyClosingEmployeeMaster.colUnnamed
    private String hireDate;                     // 입사일자 | Employee.joinDate
    private String resignDate;                   // 퇴사일자 | Employee.resignDate
    private String businessUnitName;             // 사업단명 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersName;             // 본부명 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;                // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String centerName;                   // 센터(팀) | SyClosingEmployeeMaster.name
    private String teamName;                     // 팀 | SyClosingEmployeeMaster.teamName

    // SP P_계약_유지율_01_조회 요약행 필드
    private Integer sortOrder3;                  // 순서3 (정렬용)
    private Integer sortOrder4;                  // 순서4: 0=전체합계, 1=사업단합계, 2=본부합계, 3=지점합계, null=개인FP
    private Double dropRate13_14;                // 낙폭_13_14 = 당월14회차유지율 - 전월13회차유지율
    private Double dropRate18_19;                // 낙폭_18_19
    private Double dropRate24_25;                // 낙폭_24_25
    private String businessUnitCode;             // 사업단코드 (요약행 GROUP BY용)
    private String headquartersCode;             // 본부코드
    private String subBranchCode;                // 지점코드

    public Dto0_RetentionRate(ContractMaintenanceRate03InsuranceCompanyBy entity) {
        if (entity == null) return; // 요약행 생성용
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
        private String calculationMonth;         // ContractMaintenanceRateTypeByContractGG.colUnnamed (계약_유지율_구분별계약기간.산출년월)
        private String contractStartDate;        // ContractMaintenanceRateTypeByContractGG.contractStartDate (계약_유지율_구분별계약기간.계약시작일자)
        private String contractEndDate;          // ContractMaintenanceRateTypeByContractGG.contractEndDate (계약_유지율_구분별계약기간.계약종료일자)
        private String maintenanceRateType;      // ContractMaintenanceRateTypeByContractGG.maintenanceRateType (계약_유지율_구분별계약기간.유지율구분)
        private Integer maintenanceInstallment;  // ContractMaintenanceRateTypeByContractGG.maintenanceInstallment (계약_유지율_구분별계약기간.유지회차)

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
