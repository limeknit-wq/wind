package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto2_InsuranceComparison {

    private String application;                // InsuranceProductBGSNameHOSMR.application
    private Integer applicationSerialNumber;   // InsuranceProductBGSNameHOSMR.applicationSerialNumber
    private String documentNumber;             // application + "-" + applicationSerialNumber
    private String requestDate;                // InsuranceProductBGSNameHOSMR.requestDate
    private String employeeCode;               // InsuranceProductBGSNameHOSMR.EmployeeCode
    private String policyNumber;               // InsuranceProductBGSNameHOSMR.policyNumber
    private String contractDate;               // InsuranceProductBGSNameHOSMR.contractDate
    private String contractor;                 // InsuranceProductBGSNameHOSMR.contractor
    private String birthDate;                  // InsuranceProductBGSNameHOSMR.birthDate
    private String businessNumber;             // InsuranceProductBGSNameHOSMR.businessNumber
    private String insuranceCompanyCode;       // InsuranceProductBGSNameHOSMR.insuranceCompanyCode
    private String insuranceProduct;           // InsuranceProductBGSNameHOSMR.insuranceProduct
    private String printYn;                    // InsuranceProductBGSNameHOSMR.Yn
    private String printDate;                  // InsuranceProductBGSNameHOSMR.DateValue
    private String confirmEmployeeCode;        // InsuranceProductBGSNameHOSMR.EmployeeCode2
    private String confirmDate;                // InsuranceProductBGSNameHOSMR.DateValue2
    private String registerEmployeeCode;       // InsuranceProductBGSNameHOSMR.registerEmployeeCode
    private LocalDateTime registerDate;        // InsuranceProductBGSNameHOSMR.registerDate

    private String employeeName;               // 사원명 | Employee.employeeName
    private String insuranceCompanyName;       // 보험사명 | SY_HRCODE
    private String registerEmployeeName;       // 등록사원명 | Employee.employeeName
    private String businessUnitName;           // 사업단명 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersName;           // 본부 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;              // 지점 | SyClosingEmployeeMaster.subBranchName
    private String centerName;                 // 센터(팀) | SyClosingEmployeeMaster.name
    private String teamName;                   // 팀 | SyClosingEmployeeMaster.teamName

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
