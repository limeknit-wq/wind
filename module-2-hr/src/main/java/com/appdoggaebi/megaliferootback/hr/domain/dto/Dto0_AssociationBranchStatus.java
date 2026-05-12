package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

/**
 * 협회 지점현황 DTO (insaorg:OrgCmpPgm_HYList)
 * 24 columns matching Fiddler response
 */
@Data
public class Dto0_AssociationBranchStatus {

    private String businessUnitName;          // 사업단명
    private String headquartersName;          // 본부명
    private String branchName;                // 지점명
    private String regionName;                // 지역명
    private String regionCode;                // 지역코드
    private String floorArea;                 // 평수
    private String zipCode;                   // 우편번호
    private String address;                   // 주소
    private String mobile;                    // 휴대폰
    private String phoneNumber;               // 전화번호
    private String faxNumber;                 // 팩스번호
    private String managementManager;         // 관리책임자
    private String managerBirthDate;          // 책임자생년월일
    private Integer designerCount;            // 소속설계사수
    private Integer qualifiedCount;           // 유자격자수
    private String associationDeclarationCategory; // 협회신고구분
    private String associationDeclarationDate;    // 협회신고일
    private String associationCloseDate;      // 협회폐쇄일
    private String associationBranchNumber;   // 협회지점번호
    private String associationBranchManagerName;  // 협회등록지점장명
    private String associationBranchManagerMobile; // 협회등록지점장휴대폰
    private String tmYn;                      // TM영업여부
    private String sortOrder3;                // 순서3
    private String associationRegistrationYn; // 협회등록여부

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
