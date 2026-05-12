package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import lombok.Data;

@Data
public class Dto3_EmployeeUserInfo {

    private String insuranceCompanyCode;
    private String agentCode;
    private Long serialNumber;
    private String startDate;
    private String endDate;
    private String employeeCode;
    private String settlementStoreCode;
    private String commissionDate;
    private String dismissalDate;
    private String representativeCodeYn;
    private String nonLifeAssociationRegistrationDate;
    private String nonLifeThirdRegistrationDate;
    private String enrollmentExclusionYn;
    private String uploadRegistrationDate;
    private String remarks;
    private String insurerPassword;

    /** 조인으로 채워지는 필드 */
    private String employeeName;
    private String rankCode;
    private String storeName;

    public Dto3_EmployeeUserInfo(EmployeeUserInfo entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.agentCode = entity.getAgentCode();
        this.serialNumber = entity.getSerialNumber();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.employeeCode = entity.getEmployeeCode();
        this.settlementStoreCode = entity.getSettlementStoreCode();
        this.commissionDate = entity.getCommissionDate();
        this.dismissalDate = entity.getDismissalDate();
        this.representativeCodeYn = entity.getRepresentativeCodeYn();
        this.nonLifeAssociationRegistrationDate = entity.getNonLifeAssociationRegistrationDate();
        this.nonLifeThirdRegistrationDate = entity.getNonLifeThirdRegistrationDate();
        this.enrollmentExclusionYn = entity.getEnrollmentExclusionYn();
        this.uploadRegistrationDate = entity.getUploadRegistrationDate();
        this.remarks = entity.getRemarks();
        this.insurerPassword = entity.getInsurerPassword();
    }
}
