package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import lombok.Data;

@Data
public class Dto3_EmployeeUserInfo {

    private String insuranceCompanyCode;              // ← EmployeeUserInfo.insuranceCompanyCode (사원_사용인코드.보험사코드)
    private String agentCode;                          // ← EmployeeUserInfo.agentCode (사원_사용인코드.사용인코드)
    private Long serialNumber;                         // ← EmployeeUserInfo.serialNumber (사원_사용인코드.일련번호)
    private String startDate;                          // ← EmployeeUserInfo.startDate (사원_사용인코드.시작일자)
    private String endDate;                            // ← EmployeeUserInfo.endDate (사원_사용인코드.종료일자)
    private String employeeCode;                       // ← EmployeeUserInfo.employeeCode (사원_사용인코드.사원코드)
    private String settlementStoreCode;                // ← EmployeeUserInfo.settlementStoreCode (사원_사용인코드.정산점포코드)
    private String commissionDate;                     // ← EmployeeUserInfo.commissionDate (사원_사용인코드.위촉일자)
    private String dismissalDate;                      // ← EmployeeUserInfo.dismissalDate (사원_사용인코드.해촉일자)
    private String representativeCodeYn;               // ← EmployeeUserInfo.representativeCodeYn (사원_사용인코드.대표코드여부)
    private String nonLifeAssociationRegistrationDate; // ← EmployeeUserInfo.nonLifeAssociationRegistrationDate (사원_사용인코드.손보협회등록일)
    private String nonLifeThirdRegistrationDate;       // ← EmployeeUserInfo.nonLifeThirdRegistrationDate (사원_사용인코드.손보제3등록일)
    private String enrollmentExclusionYn;              // ← EmployeeUserInfo.enrollmentExclusionYn (사원_사용인코드.재적산출제외대상여부)
    private String uploadRegistrationDate;             // ← EmployeeUserInfo.uploadRegistrationDate (사원_사용인코드.업로드_등록일자)
    private String remarks;                            // ← EmployeeUserInfo.remarks (사원_사용인코드.비고)
    private String insurerPassword;                    // ← EmployeeUserInfo.insurerPassword (사원_사용인코드.원수사비밀번호)

    /** 조인으로 채워지는 필드 */
    private String employeeName;                       // ← [enrichment] Employee.employeeName (사원마스터$$.사원명)
    private String rankCode;                           // ← [enrichment] Employee.rankCode (사원마스터$$.직위코드)
    private String storeName;                          // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) via Employee.storeCode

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
