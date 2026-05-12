package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCodeBSManagement;
import lombok.Data;

@Data
public class Dto0_InsuranceBranchCode {

    // 조직 계층 (StoreMaster JOIN)
    private String businessUnitCode;
    private String businessUnitName;
    private String headquartersCode;
    private String headquartersName;
    private String branchCode;
    private String branchName;

    // 보험사 정보
    private String insuranceCompanyName;

    // 엔티티 필드
    private String storeCode;
    private String insuranceCompanyCode;
    private String registrationBranchCode;
    private String delegationDate;
    private String managementSubBranchName;
    private String insuranceCompanySubBranchName;
    private String managementSubBranchManager;
    private String managementSubBranchManagerCode;
    private String personInCharge;
    private String mobile;
    private String contactNumber;
    private String fax;
    private String userId;
    private String password;
    private String certificationNumber;
    private String designManager;
    private String remarks;
    private String previousOrganizationCode;
    private String previousStoreCode;
    private String registerEmployeeCode;
    private String registerDate;
    private String modifyEmployeeCode;
    private String modifyDate;

    // StoreMaster 추가 필드
    private String associationBranchNumber;
    private String useYn;
    private String useYnColor;

    public Dto0_InsuranceBranchCode(StoreOSSRegistrationBranchCode entity) {
        this.storeCode = entity.getStoreCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.registrationBranchCode = entity.getRegistrationBranchCode();
        this.delegationDate = entity.getColUnnamed();
        this.managementSubBranchName = entity.getManagementSubBranchName();
        this.insuranceCompanySubBranchName = entity.getInsuranceCompanySubBranchName();
        this.managementSubBranchManager = entity.getManagementSubBranchCode();
        this.managementSubBranchManagerCode = entity.getManagementSubBranchCodeCode();
        this.personInCharge = entity.getColUnnamed2();
        this.mobile = entity.getMobile();
        this.contactNumber = entity.getColUnnamed3();
        this.fax = entity.getFax();
        this.userId = entity.getColUnnamed4();
        this.password = entity.getColUnnamed5();
        this.certificationNumber = entity.getPolicyNumber();
        this.designManager = entity.getColUnnamed6();
        this.remarks = entity.getRemarks();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toString() : null;
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toString() : null;
    }

    public Dto0_InsuranceBranchCode(StoreOSSRegistrationBranchCodeBSManagement entity) {
        this.storeCode = entity.getStoreCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.registrationBranchCode = entity.getRegistrationBranchCode();
        this.delegationDate = entity.getColUnnamed();
        this.managementSubBranchName = entity.getManagementSubBranchName();
        this.insuranceCompanySubBranchName = entity.getInsuranceCompanySubBranchName();
        this.managementSubBranchManager = entity.getManagementSubBranchCode();
        this.managementSubBranchManagerCode = entity.getManagementSubBranchCodeCode();
        this.personInCharge = entity.getColUnnamed2();
        this.mobile = entity.getMobile();
        this.contactNumber = entity.getColUnnamed3();
        this.fax = entity.getFax();
        this.userId = entity.getColUnnamed4();
        this.password = entity.getColUnnamed5();
        this.certificationNumber = entity.getPolicyNumber();
        this.designManager = entity.getColUnnamed6();
        this.remarks = entity.getRemarks();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toString() : null;
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toString() : null;
    }

    public void applyStoreMaster(Dto0_StoreMaster store) {
        if (store != null) {
            this.businessUnitCode = store.getBusinessUnitCode();
            this.headquartersCode = store.getHeadquartersCode();
            this.branchCode = store.getStoreCode();
            this.associationBranchNumber = store.getAssociationBranchNumber();
            this.useYn = store.getUseYn();
            this.useYnColor = "T".equals(store.getUseYn()) ? null : "RED";
        }
    }
}
