package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto0_StoreMaster {

    private String storeCode;              // ← StoreMaster.storeCode (점포마스터.점포코드)
    private String storeName;              // ← StoreMaster.storeName (점포마스터.점포명)
    private String storeName2;             // ← StoreMaster.storeName2 (점포마스터.점포명_단축)
    private String storeName3;             // ← StoreMaster.storeName3 (점포마스터.점포명_풀네임)
    private String homepageDisplayName;    // ← StoreMaster.homepageDisplayName (점포마스터.홈피게시명)
    private String storeClassification;    // ← StoreMaster.storeClassification (점포마스터.점포분류)
    private String storeLevel;             // ← StoreMaster.storeLevel (점포마스터.점포레벨)
    private Integer treeLevel;             // ← StoreMaster.treeLevel (점포마스터.트리레벨)
    private String directStoreCode;        // ← StoreMaster.directStoreCode (점포마스터.직상점포코드)
    private String regionCode;             // ← StoreMaster.regionCode (점포마스터.지역코드)
    private Integer levelPosition;         // ← StoreMaster.levelPosition (점포마스터.레벨위치)
    private String openDate;               // ← StoreMaster.openDate (점포마스터.개설일자)
    private String closedDate;             // ← StoreMaster.closedDate (점포마스터.폐쇄일자)
    private String lastReorganizationDate; // ← StoreMaster.lastReorganizationDate (점포마스터.최종개편일)
    private String lastReorganizationReason; // ← StoreMaster.lastReorganizationReason (점포마스터.최종개편사유)
    private String overseasYn;             // ← StoreMaster.overseasYn (점포마스터.해외여부)
    private String groupBranchCode;        // ← StoreMaster.groupBranchCode (점포마스터.그룹지점코드)
    private String sectionCode;            // ← StoreMaster.sectionCode (점포마스터.섹션코드)
    private String accountCategory;        // ← StoreMaster.accountCategory (점포마스터.계정구분)
    private String useYn;                  // ← StoreMaster.useYn (점포마스터.사용여부)
    private String displayYn;              // ← StoreMaster.displayYn (점포마스터.화면표시여부)
    private String companyCode;            // ← StoreMaster.companyCode (점포마스터.회사코드)
    private String channel;                // ← StoreMaster.channel (점포마스터.채널)
    private String headquartersCode;       // ← StoreMaster.headquartersCode (점포마스터.본부)
    private String businessUnitCode;       // ← StoreMaster.businessUnitCode (점포마스터.사업단)
    private String branchCode;             // ← StoreMaster.branchCode (점포마스터.지사)
    private String subBranchCode;          // ← StoreMaster.subBranchCode (점포마스터.지점)
    private String teamCode;               // ← StoreMaster.teamCode (점포마스터.팀)
    private String storeCode01;            // ← StoreMaster.storeCode01 (점포마스터.점포코드01)
    private String storeCode02;            // ← StoreMaster.storeCode02 (점포마스터.점포코드02)
    private String storeCode03;            // ← StoreMaster.storeCode03 (점포마스터.점포코드03)
    private String storeCode04;            // ← StoreMaster.storeCode04 (점포마스터.점포코드04)
    private String storeType;              // ← StoreMaster.storeType (점포마스터.점포구분)
    private String mentorEmployeeCode;     // ← StoreMaster.mentorEmployeeCode (점포마스터.멘토사원코드)
    private String closedStoreYn;          // ← StoreMaster.closedStoreYn (점포마스터.폐점여부)
    private String insuranceConfirmation;     // ← StoreMaster.insuranceConfirmation (점포마스터.입보확약서)
    private String locationRegionCode;        // ← StoreMaster.locationRegionCode (점포마스터.소재지지역코드)
    private String address;                   // ← StoreMaster.address (점포마스터.주소)
    private String zipCode;                   // ← StoreMaster.zipCode (점포마스터.우편번호)
    private String mobile;                    // ← StoreMaster.mobile (점포마스터.휴대폰)
    private String phoneNumber;               // ← StoreMaster.phoneNumber (점포마스터.전화번호)
    private String faxNumber;                 // ← StoreMaster.faxNumber (점포마스터.팩스번호)
    private String establishmentApprovalDate; // ← StoreMaster.establishmentApprovalDate (점포마스터.설립승인일)
    private String associationDeclarationDate; // ← StoreMaster.associationDeclarationDate (점포마스터.협회신고일)
    private String associationCloseDate;      // ← StoreMaster.associationCloseDate (점포마스터.협회폐쇄일)
    private String associationBranchNumber;   // ← StoreMaster.associationBranchNumber (점포마스터.협회지점번호)
    private String associationBranchManagerCode; // ← StoreMaster.associationBranchManagerCode (점포마스터.협회등록지점장코드)
    private String associationBranchManagerName; // ← StoreMaster.associationBranchManagerName (점포마스터.협회등록지점장명)
    private String associationBranchManagerMobile; // ← [enrichment] 네이티브 쿼리로 별도 설정 (점포마스터 컬럼 존재 여부 DB 의존)
    private String agentNumber;               // ← StoreMaster.agentNumber (점포마스터.사용인감번호)
    private String associationDeclarationName; // ← StoreMaster.associationDeclarationName (점포마스터.협회신고명)
    private String associationRegistrationYn; // ← StoreMaster.associationRegistrationYn (점포마스터.협회등록유무)
    private String floorArea;                 // ← StoreMaster.floorArea (점포마스터.평수)
    private String directControlStoreCode;    // ← StoreMaster.directControlStoreCode (점포마스터.직할점포코드)
    private String directControlYn;           // ← StoreMaster.directControlYn (점포마스터.직할여부)
    private String subBranchCodeYn;           // ← StoreMaster.subBranchCodeYn (점포마스터.지점합산여부)
    private String headBranchContract;        // ← StoreMaster.headBranchContract (점포마스터.본지사계약)
    private String commission;                // ← StoreMaster.commission (점포마스터.수수료대상유무)
    private String incomeSettlementTarget;    // ← StoreMaster.incomeSettlementTarget (점포마스터.소득정산대상유무)
    private String storeBusinessYn;           // ← StoreMaster.storeBusinessYn (점포마스터.점포영업유무)
    private String reviewTargetYn;            // ← StoreMaster.reviewTargetYn (점포마스터.심사대상유무)
    private String performance2Yn;            // ← StoreMaster.performance2Yn (점포마스터.실적포함여부)
    private String branchCodeGrade;           // ← StoreMaster.branchCodeGrade (점포마스터.지사등급)
    private BigDecimal evaluationDeductionRate; // ← StoreMaster.evaluationDeductionRate (점포마스터.평가공제율)
    private String introductionStoreCode;     // ← StoreMaster.introductionStoreCode (점포마스터.도입점포코드)
    private String parentMasterStoreCode;     // ← StoreMaster.parentMasterStoreCode (점포마스터.모점포코드)
    private String storeDateValue;            // ← StoreMaster.storeDateValue (점포마스터.점포분할일자)
    private String ov;                        // ← StoreMaster.ov (점포마스터.ov개시년월)
    private String storeType2;                // ← StoreMaster.storeType2 (점포마스터.점포유형)
    private String transferContractApply;     // ← StoreMaster.transferContractApply (점포마스터.배출이전계약적용)
    private String transferGrade;             // ← StoreMaster.transferGrade (점포마스터.배출이전등급)
    private String branchCodeSettlementTarget; // ← StoreMaster.branchCodeSettlementTarget (점포마스터.지사버전정산대상)
    private String promotionDemotionYn;       // ← StoreMaster.promotionDemotionYn (점포마스터.승감격여부)
    private String promotionDemotionDate;     // ← StoreMaster.promotionDemotionDate (점포마스터.승감격일자)
    private String directTeamYn;              // ← StoreMaster.directTeamYn (점포마스터.직할팀여부)
    private String headBranchContractSubmitter; // ← StoreMaster.headBranchContractSubmitter (점포마스터.본지사계약제출지점장)
    private String previousOrganizationCode;  // ← StoreMaster.previousOrganizationCode (점포마스터.과거조직코드)
    private String previousStoreCode;         // ← StoreMaster.previousStoreCode (점포마스터.과거점포코드)
    private String previousDirectControlStoreCode; // ← StoreMaster.previousDirectControlStoreCode (점포마스터.과거직할점포코드)
    private String representativeName;        // ← StoreMaster.representativeName (점포마스터.대표자명)
    private Long sortOrder1;                  // ← StoreMaster.sortOrder1 (점포마스터.순서1)
    private Long sortOrder2;                  // ← StoreMaster.sortOrder2 (점포마스터.순서2)
    private Long sortOrder3;                  // ← StoreMaster.sortOrder3 (점포마스터.순서3)
    private Long sortOrder4;                  // ← StoreMaster.sortOrder4 (점포마스터.순서4)
    private Long sortOrder32;                 // ← StoreMaster.sortOrder32 (점포마스터.순서3_임시)
    private String recruitEmployee;           // ← StoreMaster.recruitEmployee (점포마스터.유치사원)
    private String tMYn;                      // ← StoreMaster.tMYn (점포마스터.TM영업여부)
    private String management;                // ← StoreMaster.management (점포마스터.관리책임자)
    private String managerBirthDate;          // ← StoreMaster.managerBirthDate (점포마스터.책임자생년월일)
    private String associationDeclarationCategory; // ← StoreMaster.associationDeclarationCategory (점포마스터.협회신고구분)
    private String contributionTargetYn;      // ← StoreMaster.contributionTargetYn (점포마스터.분담금대상여부)
    private String settlement;                // ← StoreMaster.settlement (점포마스터.정산방식)
    private String partClosingYn;             // ← StoreMaster.partClosingYn (점포마스터.파트마감여부)
    private String businessUnitCodeCategoryCode; // ← StoreMaster.businessUnitCodeCategoryCode (점포마스터.사업단구분코드)
    private String om;                        // ← StoreMaster.om (점포마스터.OM)
    private String businessUnitCodeCode;      // ← StoreMaster.businessUnitCodeCode (점포마스터.사업단고유코드)
    private String remarks;                   // ← StoreMaster.remarks (점포마스터.비고)

    // enrichment name fields (조직계층 코드 → 이름 매핑)
    private String businessUnitName;       // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) where storeCode=businessUnitCode
    private String headquartersName;       // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) where storeCode=headquartersCode
    private String subBranchName;          // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) where storeCode=subBranchCode
    private String teamName;               // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) where storeCode=teamCode

    // 등록/수정 정보
    private String registerEmployeeCode;   // ← StoreMaster.registerEmployeeCode (점포마스터.등록사원코드)
    private String registerDate;           // ← StoreMaster.registerDate (점포마스터.등록일자)
    private String modifyEmployeeCode;     // ← StoreMaster.modifyEmployeeCode (점포마스터.수정사원코드)
    private String modifyDate;             // ← StoreMaster.modifyDate (점포마스터.수정일자)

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
