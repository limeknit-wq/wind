package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

/**
 * 협회 지점현황 DTO (insaorg:OrgCmpPgm_HYList)
 * 24 columns matching Fiddler response
 */
@Data
public class Dto0_AssociationBranchStatus {

    private String businessUnitName;          // 조직트리 탐색으로 설정 (서비스에서 매핑)
    private String headquartersName;          // 조직트리 탐색으로 설정 (서비스에서 매핑)
    private String branchName;                // Dto0_StoreMaster.storeName
    private String regionName;                // 지역코드→지역명 변환 (서비스에서 매핑)
    private String regionCode;                // StoreMaster.regionCode
    private String floorArea;                 // StoreMaster.floorArea
    private String zipCode;                   // StoreMaster.zipCode
    private String address;                   // StoreMaster.address
    private String mobile;                    // StoreMaster.mobile
    private String phoneNumber;               // StoreMaster.phoneNumber
    private String faxNumber;                 // StoreMaster.faxNumber
    private String managementManager;         // StoreMaster.management
    private String managerBirthDate;          // StoreMaster.managerBirthDate
    private Integer designerCount;            // 해당 점포 소속 설계사수 집계 (서비스에서 계산)
    private Integer qualifiedCount;           // 해당 점포 유자격자수 집계 (서비스에서 계산)
    private String associationDeclarationCategory; // StoreMaster.associationDeclarationCategory
    private String associationDeclarationDate;    // StoreMaster.associationDeclarationDate
    private String associationCloseDate;      // StoreMaster.associationCloseDate
    private String associationBranchNumber;   // StoreMaster.associationBranchNumber
    private String associationBranchManagerName;  // StoreMaster.associationBranchManagerName
    private String associationBranchManagerMobile; // 서비스에서 별도 매핑
    private String tmYn;                      // StoreMaster.tMYn
    private String sortOrder3;                // StoreMaster.sortOrder3
    private String associationRegistrationYn; // StoreMaster.associationRegistrationYn

    public Dto0_AssociationBranchStatus(Dto0_StoreMaster store) {
        this.branchName = store.getStoreName();
        this.regionCode = store.getRegionCode();
        this.floorArea = store.getFloorArea();
        this.zipCode = store.getZipCode();
        this.address = store.getAddress();
        this.mobile = store.getMobile();
        this.phoneNumber = store.getPhoneNumber();
        this.faxNumber = store.getFaxNumber();
        this.managementManager = store.getManagement();
        this.managerBirthDate = store.getManagerBirthDate();
        this.associationDeclarationCategory = store.getAssociationDeclarationCategory();
        this.associationDeclarationDate = store.getAssociationDeclarationDate();
        this.associationCloseDate = store.getAssociationCloseDate();
        this.associationBranchNumber = store.getAssociationBranchNumber();
        this.associationBranchManagerName = store.getAssociationBranchManagerName();
        this.tmYn = store.getTMYn();
        this.sortOrder3 = store.getSortOrder3() != null ? String.valueOf(store.getSortOrder3()) : null;
        this.associationRegistrationYn = store.getAssociationRegistrationYn();
    }
}
