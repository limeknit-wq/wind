package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "조직_지점개설신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OrganizationSubBranchGSApplication.Id.class)
public class OrganizationSubBranchGSApplication {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청년도", length = 4)
    private String applicationYear;

    @jakarta.persistence.Id
    @Column(name = "신청월도", length = 2)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "신청회차", length = 1)
    private String applicationInstallment;

    @jakarta.persistence.Id
    @Column(name = "개설처리구분", length = 5)
    private String ProcessingCategory;

    @jakarta.persistence.Id
    @Column(name = "개설처리상세", length = 5)
    private String ProcessingDetail;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "신청지점명", length = 80)
    private String applicationSubBranchName;

    @Column(name = "신청지점코드", length = 10)
    private String applicationSubBranchCode;

    @Column(name = "지점장코드", length = 10)
    private String subBranchCodeCode;

    @Column(name = "지점장명", length = 50)
    private String subBranchCodeName;

    @Column(name = "주민번호", length = 15)
    private String residentNumber;

    @Column(name = "지점장휴대전화", length = 20)
    private String subBranchCodeTelephone;

    @Column(name = "지점장협회상태", length = 15)
    private String subBranchCodeStatus;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "주소", length = 150)
    private String colUnnamed;

    @Column(name = "상세주소", length = 150)
    private String detail;

    @Column(name = "지역", length = 100)
    private String colUnnamed2;

    @Column(name = "평수", length = 20)
    private String colUnnamed3;

    @Column(name = "FAX", length = 20)
    private String fax;

    @Column(name = "변경전지점명", length = 80)
    private String changeSubBranchName;

    @Column(name = "변경전지점장코드", length = 10)
    private String changeSubBranchCodeCode;

    @Column(name = "변경전지점장명", length = 50)
    private String changeSubBranchCodeName;

    @Column(name = "변경전주민번호", length = 15)
    private String changeResidentNumber;

    @Column(name = "변경전지점장휴대전화", length = 20)
    private String changeSubBranchCodeTelephone;

    @Column(name = "변경전전화번호", length = 20)
    private String changePhoneNumber;

    @Column(name = "변경전우편번호", length = 6)
    private String changeZipCode;

    @Column(name = "변경전주소", length = 150)
    private String change;

    @Column(name = "변경전상세주소", length = 150)
    private String changeDetail;

    @Column(name = "변경전지역", length = 100)
    private String change2;

    @Column(name = "변경전평수", length = 20)
    private String change3;

    @Column(name = "변경전FAX", length = 20)
    private String changeFAX;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "본사진행상태", length = 2)
    private String PhotoStatus;

    @Column(name = "본사진행상태변경일", length = 8)
    private String PhotoStatusChange;

    @Column(name = "등기진행상태", length = 2)
    private String ProgressStatus;

    @Column(name = "등기진행상태변경일", length = 8)
    private String ProgressStatusChange;

    @Column(name = "협회진행상태", length = 2)
    private String ProgressStatus2;

    @Column(name = "협회진행상태변경일", length = 8)
    private String ProgressStatusChange2;

    @Column(name = "폐점일자", length = 8)
    private String closeDate;

    @Column(name = "폐점사유", length = 2)
    private String colUnnamed4;

    @Column(name = "폐점사유상세", length = 100)
    private String detailAlt;

    @Column(name = "파일명", length = 80)
    private String fileName;

    @Column(name = "파일경로", length = 200)
    private String filePath;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "협회등록코드", length = 30)
    private String RegistrationCode;

    @Column(name = "협회등록일", length = 8)
    private String Registration;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer serialNumber;
        private String applicationYear;
        private String application;
        private String applicationInstallment;
        private String ProcessingCategory;
        private String ProcessingDetail;
        private String headquartersCode;
        private String branchCode;
        private String applicationSubBranchName;
    }
}