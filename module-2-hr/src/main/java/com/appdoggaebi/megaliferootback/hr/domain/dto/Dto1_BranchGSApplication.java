package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.OrganizationSubBranchGSApplication;
import lombok.Data;

/**
 * 개설/변경/폐점 신청 DTO (insaorg:OrgRequestPgm_s)
 * 52 columns matching Fiddler response
 */
@Data
public class Dto1_BranchGSApplication {

    private Integer serialNumber;             // ← OrganizationSubBranchGSApplication.serialNumber (조직_지점개설신청.일련번호)
    private String applicationYear;           // ← OrganizationSubBranchGSApplication.applicationYear (조직_지점개설신청.신청년도)
    private String applicationMonth;          // ← OrganizationSubBranchGSApplication.application (조직_지점개설신청.신청월도)
    private String applicationInstallment;    // ← OrganizationSubBranchGSApplication.applicationInstallment (조직_지점개설신청.신청회차)
    private String processingCategory;        // ← OrganizationSubBranchGSApplication.ProcessingCategory (조직_지점개설신청.개설처리구분)
    private String processingDetail;          // ← OrganizationSubBranchGSApplication.ProcessingDetail (조직_지점개설신청.개설처리상세)
    private String headquartersCode;          // ← OrganizationSubBranchGSApplication.headquartersCode (조직_지점개설신청.본부코드)
    private String headquartersName;          // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) via applyStoreNames()
    private String branchCode;                // ← OrganizationSubBranchGSApplication.branchCode (조직_지점개설신청.지사코드)
    private String branchName;                // ← [enrichment] StoreMaster.storeName (점포마스터.점포명) via applyStoreNames()
    private String applicationSubBranchCode;  // ← OrganizationSubBranchGSApplication.applicationSubBranchCode (조직_지점개설신청.신청지점코드)
    private String applicationSubBranchName;  // ← OrganizationSubBranchGSApplication.applicationSubBranchName (조직_지점개설신청.신청지점명)
    private String managerCode;               // ← OrganizationSubBranchGSApplication.subBranchCodeCode (조직_지점개설신청.지점장코드)
    private String managerName;               // ← OrganizationSubBranchGSApplication.subBranchCodeName (조직_지점개설신청.지점장명)
    private String residentNumber;            // ← OrganizationSubBranchGSApplication.residentNumber (조직_지점개설신청.주민번호)
    private String phoneNumber;               // ← OrganizationSubBranchGSApplication.phoneNumber (조직_지점개설신청.전화번호)
    private String managerMobile;             // ← OrganizationSubBranchGSApplication.subBranchCodeTelephone (조직_지점개설신청.지점장휴대전화)
    private String zipCode;                   // ← OrganizationSubBranchGSApplication.zipCode (조직_지점개설신청.우편번호)
    private String address;                   // ← OrganizationSubBranchGSApplication.colUnnamed (조직_지점개설신청.주소)
    private String detailAddress;             // ← OrganizationSubBranchGSApplication.detail (조직_지점개설신청.상세주소)
    private String region;                    // ← OrganizationSubBranchGSApplication.colUnnamed2 (조직_지점개설신청.지역)
    private String floorArea;                 // ← OrganizationSubBranchGSApplication.colUnnamed3 (조직_지점개설신청.평수)
    private String managerAssociationStatus;  // ← OrganizationSubBranchGSApplication.subBranchCodeStatus (조직_지점개설신청.지점장협회상태)
    private String fax;                       // ← OrganizationSubBranchGSApplication.fax (조직_지점개설신청.FAX)
    private String prevBranchName;            // ← OrganizationSubBranchGSApplication.changeSubBranchName (조직_지점개설신청.변경전지점명)
    private String prevManagerCode;           // ← OrganizationSubBranchGSApplication.changeSubBranchCodeCode (조직_지점개설신청.변경전지점장코드)
    private String prevManagerName;           // ← OrganizationSubBranchGSApplication.changeSubBranchCodeName (조직_지점개설신청.변경전지점장명)
    private String prevResidentNumber;        // ← OrganizationSubBranchGSApplication.changeResidentNumber (조직_지점개설신청.변경전주민번호)
    private String prevPhoneNumber;           // ← OrganizationSubBranchGSApplication.changePhoneNumber (조직_지점개설신청.변경전전화번호)
    private String prevManagerMobile;         // ← OrganizationSubBranchGSApplication.changeSubBranchCodeTelephone (조직_지점개설신청.변경전지점장휴대전화)
    private String prevZipCode;               // ← OrganizationSubBranchGSApplication.changeZipCode (조직_지점개설신청.변경전우편번호)
    private String prevAddress;               // ← OrganizationSubBranchGSApplication.change (조직_지점개설신청.변경전주소)
    private String prevDetailAddress;         // ← OrganizationSubBranchGSApplication.changeDetail (조직_지점개설신청.변경전상세주소)
    private String prevRegion;                // ← OrganizationSubBranchGSApplication.change2 (조직_지점개설신청.변경전지역)
    private String prevFloorArea;             // ← OrganizationSubBranchGSApplication.change3 (조직_지점개설신청.변경전평수)
    private String prevFax;                   // ← OrganizationSubBranchGSApplication.changeFAX (조직_지점개설신청.변경전FAX)
    private String requestDate;               // ← OrganizationSubBranchGSApplication.requestDate (조직_지점개설신청.신청일자)
    private String headOfficeStatus;          // ← OrganizationSubBranchGSApplication.PhotoStatus (조직_지점개설신청.본사진행상태)
    private String headOfficeStatusDate;      // ← OrganizationSubBranchGSApplication.PhotoStatusChange (조직_지점개설신청.본사진행상태변경일)
    private String registrationStatus;        // ← OrganizationSubBranchGSApplication.ProgressStatus (조직_지점개설신청.등기진행상태)
    private String registrationStatusDate;    // ← OrganizationSubBranchGSApplication.ProgressStatusChange (조직_지점개설신청.등기진행상태변경일)
    private String associationStatus;         // ← OrganizationSubBranchGSApplication.ProgressStatus2 (조직_지점개설신청.협회진행상태)
    private String associationStatusDate;     // ← OrganizationSubBranchGSApplication.ProgressStatusChange2 (조직_지점개설신청.협회진행상태변경일)
    private String closeDate;                 // ← OrganizationSubBranchGSApplication.closeDate (조직_지점개설신청.폐점일자)
    private String closeReason;               // ← OrganizationSubBranchGSApplication.colUnnamed4 (조직_지점개설신청.폐점사유)
    private String closeReasonDetail;         // ← OrganizationSubBranchGSApplication.detailAlt (조직_지점개설신청.폐점사유상세)
    private String fileName;                  // ← OrganizationSubBranchGSApplication.fileName (조직_지점개설신청.파일명)
    private String filePath;                  // ← OrganizationSubBranchGSApplication.filePath (조직_지점개설신청.파일경로)
    private String remarks;                   // ← OrganizationSubBranchGSApplication.remarks (조직_지점개설신청.비고)
    private String associationRegistrationCode; // ← OrganizationSubBranchGSApplication.RegistrationCode (조직_지점개설신청.협회등록코드)
    private String associationRegistrationDate; // ← OrganizationSubBranchGSApplication.Registration (조직_지점개설신청.협회등록일)
    private String chk;                       // ← [미사용] 프론트 UI 체크박스용 (항상 null)

    public Dto1_BranchGSApplication(OrganizationSubBranchGSApplication entity) {
        this.serialNumber = entity.getSerialNumber();
        this.applicationYear = entity.getApplicationYear();
        this.applicationMonth = entity.getApplication();
        this.applicationInstallment = entity.getApplicationInstallment();
        this.processingCategory = entity.getProcessingCategory();
        this.processingDetail = entity.getProcessingDetail();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.applicationSubBranchCode = entity.getApplicationSubBranchCode();
        this.applicationSubBranchName = entity.getApplicationSubBranchName();
        this.managerCode = entity.getSubBranchCodeCode();
        this.managerName = entity.getSubBranchCodeName();
        this.residentNumber = entity.getResidentNumber();
        this.phoneNumber = entity.getPhoneNumber();
        this.managerMobile = entity.getSubBranchCodeTelephone();
        this.managerAssociationStatus = entity.getSubBranchCodeStatus();
        this.zipCode = entity.getZipCode();
        this.address = entity.getColUnnamed();
        this.detailAddress = entity.getDetail();
        this.region = entity.getColUnnamed2();
        this.floorArea = entity.getColUnnamed3();
        this.fax = entity.getFax();
        this.prevBranchName = entity.getChangeSubBranchName();
        this.prevManagerCode = entity.getChangeSubBranchCodeCode();
        this.prevManagerName = entity.getChangeSubBranchCodeName();
        this.prevResidentNumber = entity.getChangeResidentNumber();
        this.prevPhoneNumber = entity.getChangePhoneNumber();
        this.prevManagerMobile = entity.getChangeSubBranchCodeTelephone();
        this.prevZipCode = entity.getChangeZipCode();
        this.prevAddress = entity.getChange();
        this.prevDetailAddress = entity.getChangeDetail();
        this.prevRegion = entity.getChange2();
        this.prevFloorArea = entity.getChange3();
        this.prevFax = entity.getChangeFAX();
        this.requestDate = entity.getRequestDate();
        this.headOfficeStatus = entity.getPhotoStatus();
        this.headOfficeStatusDate = entity.getPhotoStatusChange();
        this.registrationStatus = entity.getProgressStatus();
        this.registrationStatusDate = entity.getProgressStatusChange();
        this.associationStatus = entity.getProgressStatus2();
        this.associationStatusDate = entity.getProgressStatusChange2();
        this.closeDate = entity.getCloseDate();
        this.closeReason = entity.getColUnnamed4();
        this.closeReasonDetail = entity.getDetailAlt();
        this.fileName = entity.getFileName();
        this.filePath = entity.getFilePath();
        this.remarks = entity.getRemarks();
        this.associationRegistrationCode = entity.getRegistrationCode();
        this.associationRegistrationDate = entity.getRegistration();
    }

    public void applyStoreNames(String hqName, String branchName) {
        this.headquartersName = hqName;
        this.branchName = branchName;
    }
}
