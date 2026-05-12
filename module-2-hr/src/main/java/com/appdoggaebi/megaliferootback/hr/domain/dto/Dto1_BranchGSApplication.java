package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.OrganizationSubBranchGSApplication;
import lombok.Data;

/**
 * 개설/변경/폐점 신청 DTO (insaorg:OrgRequestPgm_s)
 * 52 columns matching Fiddler response
 */
@Data
public class Dto1_BranchGSApplication {

    private Integer serialNumber;             // 일련번호
    private String applicationYear;           // 신청년도
    private String applicationMonth;          // 신청월도
    private String applicationInstallment;    // 신청회차
    private String processingCategory;        // 개설처리구분
    private String processingDetail;          // 개설처리상세
    private String headquartersCode;          // 본부코드
    private String headquartersName;          // 본부명
    private String branchCode;                // 지사코드
    private String branchName;                // 지사명
    private String applicationSubBranchCode;  // 신청지점코드
    private String applicationSubBranchName;  // 신청지점명
    private String managerCode;               // 지점장코드
    private String managerName;               // 지점장명
    private String residentNumber;            // 주민번호
    private String phoneNumber;               // 전화번호
    private String managerMobile;             // 지점장휴대전화
    private String zipCode;                   // 우편번호
    private String address;                   // 주소
    private String detailAddress;             // 상세주소
    private String region;                    // 지역
    private String floorArea;                 // 평수
    private String managerAssociationStatus;  // 지점장협회상태
    private String fax;                       // FAX
    private String prevBranchName;            // 변경전지점명
    private String prevManagerCode;           // 변경전지점장코드
    private String prevManagerName;           // 변경전지점장명
    private String prevResidentNumber;        // 변경전주민번호
    private String prevPhoneNumber;           // 변경전전화번호
    private String prevManagerMobile;         // 변경전지점장휴대전화
    private String prevZipCode;               // 변경전우편번호
    private String prevAddress;               // 변경전주소
    private String prevDetailAddress;         // 변경전상세주소
    private String prevRegion;                // 변경전지역
    private String prevFloorArea;             // 변경전평수
    private String prevFax;                   // 변경전FAX
    private String requestDate;               // 신청일자
    private String headOfficeStatus;          // 본사진행상태
    private String headOfficeStatusDate;      // 본사진행상태변경일
    private String registrationStatus;        // 등기진행상태
    private String registrationStatusDate;    // 등기진행상태변경일
    private String associationStatus;         // 협회진행상태
    private String associationStatusDate;     // 협회진행상태변경일
    private String closeDate;                 // 폐점일자
    private String closeReason;               // 폐점사유
    private String closeReasonDetail;         // 폐점사유상세
    private String fileName;                  // 파일명
    private String filePath;                  // 파일경로
    private String remarks;                   // 비고
    private String associationRegistrationCode; // 협회등록코드
    private String associationRegistrationDate; // 협회등록일
    private String chk;                       // CHK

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
