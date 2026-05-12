package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto2_InsuranceComparison {

    private String application;
    private Integer applicationSerialNumber;
    private String documentNumber;
    private String requestDate;
    private String employeeCode;
    private String policyNumber;
    private String contractDate;
    private String contractor;
    private String birthDate;
    private String businessNumber;
    private String insuranceCompanyCode;
    private String insuranceProduct;
    private String printYn;
    private String printDate;
    private String confirmEmployeeCode;
    private String confirmDate;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;

    // enrichment
    private String employeeName;
    private String insuranceCompanyName;
    private String registerEmployeeName;
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;

    public Dto2_InsuranceComparison(InsuranceProductBGSNameHOSMR entity) {
        this.application = entity.getApplication();
        this.applicationSerialNumber = entity.getApplicationSerialNumber();
        this.documentNumber = entity.getApplication() + "-" + entity.getApplicationSerialNumber();
        this.requestDate = entity.getRequestDate();
        this.employeeCode = entity.getEmployeeCode();
        this.policyNumber = entity.getPolicyNumber();
        this.contractDate = entity.getContractDate();
        this.contractor = entity.getContractor();
        this.birthDate = entity.getBirthDate();
        this.businessNumber = entity.getBusinessNumber();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.insuranceProduct = entity.getInsuranceProduct();
        this.printYn = entity.getYn();
        this.printDate = entity.getDateValue();
        this.confirmEmployeeCode = entity.getEmployeeCode2();
        this.confirmDate = entity.getDateValue2();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
    }
}
