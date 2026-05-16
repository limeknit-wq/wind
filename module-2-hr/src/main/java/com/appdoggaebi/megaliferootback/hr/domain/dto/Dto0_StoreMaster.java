package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto0_StoreMaster {

    private String storeCode;              // StoreMaster.storeCode
    private String storeName;              // StoreMaster.storeName
    private String storeName2;             // StoreMaster.storeName2
    private String storeName3;             // StoreMaster.storeName3
    private String homepageDisplayName;    // StoreMaster.homepageDisplayName
    private String storeClassification;    // StoreMaster.storeClassification
    private String storeLevel;             // StoreMaster.storeLevel
    private Integer treeLevel;             // StoreMaster.treeLevel
    private String directStoreCode;        // StoreMaster.directStoreCode
    private String regionCode;             // StoreMaster.regionCode
    private Integer levelPosition;         // StoreMaster.levelPosition
    private String openDate;               // StoreMaster.openDate
    private String closedDate;             // StoreMaster.closedDate
    private String lastReorganizationDate; // StoreMaster.lastReorganizationDate
    private String lastReorganizationReason; // StoreMaster.lastReorganizationReason
    private String overseasYn;             // StoreMaster.overseasYn
    private String groupBranchCode;        // StoreMaster.groupBranchCode
    private String sectionCode;            // StoreMaster.sectionCode
    private String accountCategory;        // StoreMaster.accountCategory
    private String useYn;                  // StoreMaster.useYn
    private String displayYn;              // StoreMaster.displayYn
    private String companyCode;            // StoreMaster.companyCode
    private String channel;                // StoreMaster.channel
    private String headquartersCode;       // StoreMaster.headquartersCode
    private String businessUnitCode;       // StoreMaster.businessUnitCode
    private String branchCode;             // StoreMaster.branchCode
    private String subBranchCode;          // StoreMaster.subBranchCode
    private String teamCode;               // StoreMaster.teamCode
    private String storeCode01;            // StoreMaster.storeCode01
    private String storeCode02;            // StoreMaster.storeCode02
    private String storeCode03;            // StoreMaster.storeCode03
    private String storeCode04;            // StoreMaster.storeCode04
    private String storeType;              // StoreMaster.storeType
    private String mentorEmployeeCode;     // StoreMaster.mentorEmployeeCode
    private String closedStoreYn;          // StoreMaster.closedStoreYn
    private String insuranceConfirmation;     // StoreMaster.insuranceConfirmation
    private String locationRegionCode;        // StoreMaster.locationRegionCode
    private String address;                   // StoreMaster.address
    private String zipCode;                   // StoreMaster.zipCode
    private String mobile;                    // StoreMaster.mobile
    private String phoneNumber;               // StoreMaster.phoneNumber
    private String faxNumber;                 // StoreMaster.faxNumber
    private String establishmentApprovalDate; // StoreMaster.establishmentApprovalDate
    private String associationDeclarationDate; // StoreMaster.associationDeclarationDate
    private String associationCloseDate;      // StoreMaster.associationCloseDate
    private String associationBranchNumber;   // StoreMaster.associationBranchNumber
    private String associationBranchManagerCode; // StoreMaster.associationBranchManagerCode
    private String associationBranchManagerName; // StoreMaster.associationBranchManagerName
    private String associationBranchManagerMobile; // 네이티브 쿼리로 별도 설정
    private String agentNumber;               // StoreMaster.agentNumber
    private String associationDeclarationName; // StoreMaster.associationDeclarationName
    private String associationRegistrationYn; // StoreMaster.associationRegistrationYn
    private String floorArea;                 // StoreMaster.floorArea
    private String directControlStoreCode;    // StoreMaster.directControlStoreCode
    private String directControlYn;           // StoreMaster.directControlYn
    private String subBranchCodeYn;           // StoreMaster.subBranchCodeYn
    private String headBranchContract;        // StoreMaster.headBranchContract
    private String commission;                // StoreMaster.commission
    private String incomeSettlementTarget;    // StoreMaster.incomeSettlementTarget
    private String storeBusinessYn;           // StoreMaster.storeBusinessYn
    private String reviewTargetYn;            // StoreMaster.reviewTargetYn
    private String performance2Yn;            // StoreMaster.performance2Yn
    private String branchCodeGrade;           // StoreMaster.branchCodeGrade
    private BigDecimal evaluationDeductionRate; // StoreMaster.evaluationDeductionRate
    private String introductionStoreCode;     // StoreMaster.introductionStoreCode
    private String parentMasterStoreCode;     // StoreMaster.parentMasterStoreCode
    private String storeDateValue;            // StoreMaster.storeDateValue
    private String ov;                        // StoreMaster.ov
    private String storeType2;                // StoreMaster.storeType2
    private String transferContractApply;     // StoreMaster.transferContractApply
    private String transferGrade;             // StoreMaster.transferGrade
    private String branchCodeSettlementTarget; // StoreMaster.branchCodeSettlementTarget
    private String promotionDemotionYn;       // StoreMaster.promotionDemotionYn
    private String promotionDemotionDate;     // StoreMaster.promotionDemotionDate
    private String directTeamYn;              // StoreMaster.directTeamYn
    private String headBranchContractSubmitter; // StoreMaster.headBranchContractSubmitter
    private String previousOrganizationCode;  // StoreMaster.previousOrganizationCode
    private String previousStoreCode;         // StoreMaster.previousStoreCode
    private String previousDirectControlStoreCode; // StoreMaster.previousDirectControlStoreCode
    private String representativeName;        // StoreMaster.representativeName
    private Long sortOrder1;                  // StoreMaster.sortOrder1
    private Long sortOrder2;                  // StoreMaster.sortOrder2
    private Long sortOrder3;                  // StoreMaster.sortOrder3
    private Long sortOrder4;                  // StoreMaster.sortOrder4
    private Long sortOrder32;                 // StoreMaster.sortOrder32
    private String recruitEmployee;           // StoreMaster.recruitEmployee
    private String tMYn;                      // StoreMaster.tMYn
    private String management;                // StoreMaster.management
    private String managerBirthDate;          // StoreMaster.managerBirthDate
    private String associationDeclarationCategory; // StoreMaster.associationDeclarationCategory
    private String contributionTargetYn;      // StoreMaster.contributionTargetYn
    private String settlement;                // StoreMaster.settlement
    private String partClosingYn;             // StoreMaster.partClosingYn
    private String businessUnitCodeCategoryCode; // StoreMaster.businessUnitCodeCategoryCode
    private String om;                        // StoreMaster.om
    private String businessUnitCodeCode;      // StoreMaster.businessUnitCodeCode
    private String remarks;                   // StoreMaster.remarks

    private String businessUnitName;       // 사업단명 | StoreMaster.storeName (businessUnitCode)
    private String headquartersName;       // 본부명 | StoreMaster.storeName (headquartersCode)
    private String subBranchName;          // 지점명 | StoreMaster.storeName (subBranchCode)
    private String teamName;               // 팀명 | StoreMaster.storeName (teamCode)
    private String centerCode;             // 센터코드 (storeClassification=06)
    private String centerName;             // 센터명

    private String registerEmployeeCode;
    private String registerDate;
    private String modifyEmployeeCode;
    private String modifyDate;

    public Dto0_StoreMaster(StoreMaster entity) {
        this.storeCode = entity.getStoreCode();
        this.storeName = entity.getStoreName();
        this.storeName2 = entity.getStoreName2();
        this.storeName3 = entity.getStoreName3();
        this.homepageDisplayName = entity.getHomepageDisplayName();
        this.storeClassification = entity.getStoreClassification();
        this.storeLevel = entity.getStoreLevel();
        this.treeLevel = entity.getTreeLevel();
        this.directStoreCode = entity.getDirectStoreCode();
        this.regionCode = entity.getRegionCode();
        this.levelPosition = entity.getLevelPosition();
        this.openDate = entity.getOpenDate();
        this.closedDate = entity.getClosedDate();
        this.lastReorganizationDate = entity.getLastReorganizationDate();
        this.lastReorganizationReason = entity.getLastReorganizationReason();
        this.overseasYn = entity.getOverseasYn();
        this.groupBranchCode = entity.getGroupBranchCode();
        this.sectionCode = entity.getSectionCode();
        this.accountCategory = entity.getAccountCategory();
        this.useYn = entity.getUseYn();
        this.displayYn = entity.getDisplayYn();
        this.companyCode = entity.getCompanyCode();
        this.channel = entity.getChannel();
        this.headquartersCode = entity.getHeadquartersCode();
        this.businessUnitCode = entity.getBusinessUnitCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.teamCode = entity.getTeamCode();
        this.storeCode01 = entity.getStoreCode01();
        this.storeCode02 = entity.getStoreCode02();
        this.storeCode03 = entity.getStoreCode03();
        this.storeCode04 = entity.getStoreCode04();
        this.storeType = entity.getStoreType();
        this.mentorEmployeeCode = entity.getMentorEmployeeCode();
        this.closedStoreYn = entity.getClosedStoreYn();
        this.insuranceConfirmation = entity.getInsuranceConfirmation();
        this.locationRegionCode = entity.getLocationRegionCode();
        this.address = entity.getAddress();
        this.zipCode = entity.getZipCode();
        this.mobile = entity.getMobile();
        this.phoneNumber = entity.getPhoneNumber();
        this.faxNumber = entity.getFaxNumber();
        this.establishmentApprovalDate = entity.getEstablishmentApprovalDate();
        this.associationDeclarationDate = entity.getAssociationDeclarationDate();
        this.associationCloseDate = entity.getAssociationCloseDate();
        this.associationBranchNumber = entity.getAssociationBranchNumber();
        this.associationBranchManagerCode = entity.getAssociationBranchManagerCode();
        this.associationBranchManagerName = entity.getAssociationBranchManagerName();
        // associationBranchManagerMobile is populated separately via native query (column may not exist in all DBs)
        this.agentNumber = entity.getAgentNumber();
        this.associationDeclarationName = entity.getAssociationDeclarationName();
        this.associationRegistrationYn = entity.getAssociationRegistrationYn();
        this.floorArea = entity.getFloorArea();
        this.directControlStoreCode = entity.getDirectControlStoreCode();
        this.directControlYn = entity.getDirectControlYn();
        this.subBranchCodeYn = entity.getSubBranchCodeYn();
        this.headBranchContract = entity.getHeadBranchContract();
        this.commission = entity.getCommission();
        this.incomeSettlementTarget = entity.getIncomeSettlementTarget();
        this.storeBusinessYn = entity.getStoreBusinessYn();
        this.reviewTargetYn = entity.getReviewTargetYn();
        this.performance2Yn = entity.getPerformance2Yn();
        this.branchCodeGrade = entity.getBranchCodeGrade();
        this.evaluationDeductionRate = entity.getEvaluationDeductionRate();
        this.introductionStoreCode = entity.getIntroductionStoreCode();
        this.parentMasterStoreCode = entity.getParentMasterStoreCode();
        this.storeDateValue = entity.getStoreDateValue();
        this.ov = entity.getOv();
        this.storeType2 = entity.getStoreType2();
        this.transferContractApply = entity.getTransferContractApply();
        this.transferGrade = entity.getTransferGrade();
        this.branchCodeSettlementTarget = entity.getBranchCodeSettlementTarget();
        this.promotionDemotionYn = entity.getPromotionDemotionYn();
        this.promotionDemotionDate = entity.getPromotionDemotionDate();
        this.directTeamYn = entity.getDirectTeamYn();
        this.headBranchContractSubmitter = entity.getHeadBranchContractSubmitter();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.previousDirectControlStoreCode = entity.getPreviousDirectControlStoreCode();
        this.representativeName = entity.getRepresentativeName();
        this.sortOrder1 = entity.getSortOrder1();
        this.sortOrder2 = entity.getSortOrder2();
        this.sortOrder3 = entity.getSortOrder3();
        this.sortOrder4 = entity.getSortOrder4();
        this.sortOrder32 = entity.getSortOrder32();
        this.recruitEmployee = entity.getRecruitEmployee();
        this.tMYn = entity.getTMYn();
        this.management = entity.getManagement();
        this.managerBirthDate = entity.getManagerBirthDate();
        this.associationDeclarationCategory = entity.getAssociationDeclarationCategory();
        this.contributionTargetYn = entity.getContributionTargetYn();
        this.settlement = entity.getSettlement();
        this.partClosingYn = entity.getPartClosingYn();
        this.businessUnitCodeCategoryCode = entity.getBusinessUnitCodeCategoryCode();
        this.om = entity.getOm();
        this.businessUnitCodeCode = entity.getBusinessUnitCodeCode();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate() != null
                ? entity.getRegisterDate().toString().replace("T", " ") : null;
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate() != null
                ? entity.getModifyDate().toString().replace("T", " ") : null;
    }
}
