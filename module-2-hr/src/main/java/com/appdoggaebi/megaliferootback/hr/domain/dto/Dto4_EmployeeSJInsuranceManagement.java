package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSJInsuranceManagement;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto4_EmployeeSJInsuranceManagement {

    private String employeeCode;                    // ← EmployeeSJInsuranceManagement.employeeCode (사원_산재보험관리.사원코드)
    private String Category;                         // ← EmployeeSJInsuranceManagement.Category (사원_산재보험관리.산재구분)
    private String applicationCategory;              // ← EmployeeSJInsuranceManagement.applicationCategory (사원_산재보험관리.신청구분)
    private String requestDate;                      // ← EmployeeSJInsuranceManagement.requestDate (사원_산재보험관리.신청일자)
    private String progressStatus;                   // ← EmployeeSJInsuranceManagement.progressStatus (사원_산재보험관리.진행상태)
    private String DateValue;                        // ← EmployeeSJInsuranceManagement.DateValue (사원_산재보험관리.입직_이직일자)
    private String Application;                      // ← EmployeeSJInsuranceManagement.Application (사원_산재보험관리.보류신청사유)
    private String colUnnamed;                       // ← EmployeeSJInsuranceManagement.colUnnamed (사원_산재보험관리.이직사유)
    private String etc;                              // ← EmployeeSJInsuranceManagement.etc (사원_산재보험관리.기타사유)
    private String Code;                             // ← EmployeeSJInsuranceManagement.Code (사원_산재보험관리.직종코드)
    private String Application2;                     // ← EmployeeSJInsuranceManagement.Application2 (사원_산재보험관리.미신청사유)
    private String businessUnitApprovalEmployeeCode; // ← EmployeeSJInsuranceManagement.businessUnitApprovalEmployeeCode (사원_산재보험관리.사업단승인사원코드)
    private String businessUnitProcessDate;          // ← EmployeeSJInsuranceManagement.businessUnitProcessDate (사원_산재보험관리.사업단처리일자)
    private String colUnnamed2;                      // ← EmployeeSJInsuranceManagement.colUnnamed2 (사원_산재보험관리.적용제외)
    private String DateValue2;                       // ← EmployeeSJInsuranceManagement.DateValue2 (사원_산재보험관리.팩스발송일자)
    private String headOfficeApprovalEmployeeCode;   // ← EmployeeSJInsuranceManagement.headOfficeApprovalEmployeeCode (사원_산재보험관리.본사승인사원코드)
    private String headOfficeProcessDate;            // ← EmployeeSJInsuranceManagement.headOfficeProcessDate (사원_산재보험관리.본사처리일자)
    private String processing;                       // ← EmployeeSJInsuranceManagement.processing (사원_산재보험관리.처리대상월)
    private String holdReason;                       // ← EmployeeSJInsuranceManagement.holdReason (사원_산재보험관리.보류사유)
    private String remarks;                          // ← EmployeeSJInsuranceManagement.remarks (사원_산재보험관리.비고)
    private String registerEmployeeCode;             // ← EmployeeSJInsuranceManagement.registerEmployeeCode (사원_산재보험관리.등록사원코드)
    private LocalDateTime registerDate;              // ← EmployeeSJInsuranceManagement.registerDate (사원_산재보험관리.등록일자)
    private String modifyEmployeeCode;               // ← EmployeeSJInsuranceManagement.modifyEmployeeCode (사원_산재보험관리.수정사원코드)
    private LocalDateTime modifyDate;                // ← EmployeeSJInsuranceManagement.modifyDate (사원_산재보험관리.수정일자)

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
