package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCodeBSManagement;
import lombok.Data;

@Data
public class Dto0_InsuranceBranchCode {

    // StoreMaster (applyStoreMaster)
    private String businessUnitCode;       // StoreMaster.businessUnitCode
    private String businessUnitName;       // 사업단 | StoreMaster.storeName
    private String headquartersCode;       // StoreMaster.headquartersCode
    private String headquartersName;       // 본부 | StoreMaster.storeName
    private String branchCode;             // StoreMaster.storeCode
    private String branchName;             // 지점 | StoreMaster.storeName

    private String insuranceCompanyName;   // SY_HRCODE (보험사코드→명)

    // StoreOSSRegistrationBranchCode
    private String storeCode;
    private String insuranceCompanyCode;
    private String registrationBranchCode;
    private String delegationDate;              // .colUnnamed
    private String managementSubBranchName;
    private String insuranceCompanySubBranchName;
    private String managementSubBranchManager;      // .managementSubBranchCode
    private String managementSubBranchManagerCode;   // .managementSubBranchCodeCode
    private String personInCharge;              // .colUnnamed2
    private String mobile;
    private String contactNumber;               // .colUnnamed3
    private String fax;
    private String userId;                      // .colUnnamed4
    private String password;                    // .colUnnamed5
    private String certificationNumber;         // .policyNumber
    private String designManager;               // .colUnnamed6
    private String remarks;
    private String previousOrganizationCode;
    private String previousStoreCode;
    private String registerEmployeeCode;
    private String registerDate;
    private String modifyEmployeeCode;
    private String modifyDate;

    // StoreMaster (applyStoreMaster)
    private String associationBranchNumber; // StoreMaster.associationBranchNumber
    private String useYn;                   // StoreMaster.useYn
    private String useYnColor;              // useYn != "T" ? "RED" : null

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
