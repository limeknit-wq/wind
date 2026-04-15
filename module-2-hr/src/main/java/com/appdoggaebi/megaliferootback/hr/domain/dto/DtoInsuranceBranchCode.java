package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import lombok.Data;

@Data
public class DtoInsuranceBranchCode {

    private String storeCode;
    private String insuranceCompanyCode;
    private String registrationBranchCode;
    private String managementSubBranchName;
    private String insuranceCompanySubBranchName;
    private String managementSubBranchCode;
    private String managementSubBranchCodeCode;
    private String mobile;
    private String fax;
    private String remarks;

    // StoreMaster에서 가져오는 조직 정보
    private String businessUnitCode;
    private String headquartersCode;
    private String branchCode;
    private String associationBranchNumber;
    private String closedStoreYn;
    private String representativeName;
    private String phoneNumber;
    private String management;
    private String faxNumber;
    private String agentNumber;

    // 엔티티 필드 매핑
    private String userId;
    private String password;

    public DtoInsuranceBranchCode(StoreOSSRegistrationBranchCode entity) {
        this.storeCode = entity.getStoreCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.registrationBranchCode = entity.getRegistrationBranchCode();
        this.managementSubBranchName = entity.getManagementSubBranchName();
        this.insuranceCompanySubBranchName = entity.getInsuranceCompanySubBranchName();
        this.managementSubBranchCode = entity.getManagementSubBranchCode();
        this.managementSubBranchCodeCode = entity.getManagementSubBranchCodeCode();
        this.mobile = entity.getMobile();
        this.fax = entity.getFax();
        this.remarks = entity.getRemarks();
        this.userId = entity.getColUnnamed4();
        this.password = entity.getColUnnamed5();
    }

    public void applyStoreMaster(DtoStoreMaster store) {
        if (store != null) {
            this.businessUnitCode = store.getBusinessUnitCode();
            this.headquartersCode = store.getHeadquartersCode();
            this.branchCode = store.getBranchCode();
            this.associationBranchNumber = store.getAssociationBranchNumber();
            this.closedStoreYn = store.getClosedStoreYn();
            this.representativeName = store.getRepresentativeName();
            this.phoneNumber = store.getPhoneNumber();
            this.management = store.getManagement();
            this.faxNumber = store.getFaxNumber();
            this.agentNumber = store.getAgentNumber();
        }
    }
}
