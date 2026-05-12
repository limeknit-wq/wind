package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSJInsuranceManagement;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto4_EmployeeSJInsuranceManagement {

    private String employeeCode;
    private String Category;
    private String applicationCategory;
    private String requestDate;
    private String progressStatus;
    private String DateValue;
    private String Application;
    private String colUnnamed;
    private String etc;
    private String Code;
    private String Application2;
    private String businessUnitApprovalEmployeeCode;
    private String businessUnitProcessDate;
    private String colUnnamed2;
    private String DateValue2;
    private String headOfficeApprovalEmployeeCode;
    private String headOfficeProcessDate;
    private String processing;
    private String holdReason;
    private String remarks;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    public Dto4_EmployeeSJInsuranceManagement(EmployeeSJInsuranceManagement entity) {
        this.employeeCode = entity.getEmployeeCode();
        this.Category = entity.getCategory();
        this.applicationCategory = entity.getApplicationCategory();
        this.requestDate = entity.getRequestDate();
        this.progressStatus = entity.getProgressStatus();
        this.DateValue = entity.getDateValue();
        this.Application = entity.getApplication();
        this.colUnnamed = entity.getColUnnamed();
        this.etc = entity.getEtc();
        this.Code = entity.getCode();
        this.Application2 = entity.getApplication2();
        this.businessUnitApprovalEmployeeCode = entity.getBusinessUnitApprovalEmployeeCode();
        this.businessUnitProcessDate = entity.getBusinessUnitProcessDate();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.DateValue2 = entity.getDateValue2();
        this.headOfficeApprovalEmployeeCode = entity.getHeadOfficeApprovalEmployeeCode();
        this.headOfficeProcessDate = entity.getHeadOfficeProcessDate();
        this.processing = entity.getProcessing();
        this.holdReason = entity.getHoldReason();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }
}
