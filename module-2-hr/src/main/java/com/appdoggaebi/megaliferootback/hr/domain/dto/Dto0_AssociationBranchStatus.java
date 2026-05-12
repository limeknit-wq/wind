package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

/**
 * 협회 지점현황 DTO (insaorg:OrgCmpPgm_HYList)
 * 24 columns matching Fiddler response
 */
@Data
public class Dto0_AssociationBranchStatus {

    private String businessUnitName;          // ← [enrichment] 조직트리 탐색으로 설정 (서비스에서 매핑)
    private String headquartersName;          // ← [enrichment] 조직트리 탐색으로 설정 (서비스에서 매핑)
    private String branchName;                // ← Dto0_StoreMaster.storeName (점포마스터.점포명)
    private String regionName;                // ← [enrichment] 지역코드→지역명 변환 (서비스에서 매핑)
    private String regionCode;                // ← Dto0_StoreMaster.regionCode ← StoreMaster.regionCode (점포마스터.지역코드)
    private String floorArea;                 // ← Dto0_StoreMaster.floorArea ← StoreMaster.floorArea (점포마스터.평수)
    private String zipCode;                   // ← Dto0_StoreMaster.zipCode ← StoreMaster.zipCode (점포마스터.우편번호)
    private String address;                   // ← Dto0_StoreMaster.address ← StoreMaster.address (점포마스터.주소)
    private String mobile;                    // ← Dto0_StoreMaster.mobile ← StoreMaster.mobile (점포마스터.휴대폰)
    private String phoneNumber;               // ← Dto0_StoreMaster.phoneNumber ← StoreMaster.phoneNumber (점포마스터.전화번호)
    private String faxNumber;                 // ← Dto0_StoreMaster.faxNumber ← StoreMaster.faxNumber (점포마스터.팩스번호)
    private String managementManager;         // ← Dto0_StoreMaster.management ← StoreMaster.management (점포마스터.관리책임자)
    private String managerBirthDate;          // ← Dto0_StoreMaster.managerBirthDate ← StoreMaster.managerBirthDate (점포마스터.책임자생년월일)
    private Integer designerCount;            // ← [계산] 해당 점포 소속 설계사수 집계 (서비스에서 계산)
    private Integer qualifiedCount;           // ← [계산] 해당 점포 유자격자수 집계 (서비스에서 계산)
    private String associationDeclarationCategory; // ← Dto0_StoreMaster.associationDeclarationCategory ← StoreMaster.associationDeclarationCategory (점포마스터.협회신고구분)
    private String associationDeclarationDate;    // ← Dto0_StoreMaster.associationDeclarationDate ← StoreMaster.associationDeclarationDate (점포마스터.협회신고일)
    private String associationCloseDate;      // ← Dto0_StoreMaster.associationCloseDate ← StoreMaster.associationCloseDate (점포마스터.협회폐쇄일)
    private String associationBranchNumber;   // ← Dto0_StoreMaster.associationBranchNumber ← StoreMaster.associationBranchNumber (점포마스터.협회지점번호)
    private String associationBranchManagerName;  // ← Dto0_StoreMaster.associationBranchManagerName ← StoreMaster.associationBranchManagerName (점포마스터.협회등록지점장명)
    private String associationBranchManagerMobile; // ← [enrichment] 서비스에서 별도 매핑 (점포마스터 컬럼 미확인)
    private String tmYn;                      // ← Dto0_StoreMaster.tMYn ← StoreMaster.tMYn (점포마스터.TM영업여부)
    private String sortOrder3;                // ← Dto0_StoreMaster.sortOrder3 ← StoreMaster.sortOrder3 (점포마스터.순서3)
    private String associationRegistrationYn; // ← Dto0_StoreMaster.associationRegistrationYn ← StoreMaster.associationRegistrationYn (점포마스터.협회등록유무)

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
