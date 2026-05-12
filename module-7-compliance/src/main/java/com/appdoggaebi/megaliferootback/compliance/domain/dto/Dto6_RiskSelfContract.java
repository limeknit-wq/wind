package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGSContract;
import lombok.Data;

@Data
public class Dto6_RiskSelfContract {

    private String baseMonth;
    private String employeeCode;
    private String registration;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String registrationAlt;
    private String remarks;

    public Dto6_RiskSelfContract(RiskGSContract entity) {
        this.baseMonth = entity.getBaseMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.registration = entity.getRegistration();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.registrationAlt = entity.getRegistrationAlt();
        this.remarks = entity.getRemarks();
    }
}
