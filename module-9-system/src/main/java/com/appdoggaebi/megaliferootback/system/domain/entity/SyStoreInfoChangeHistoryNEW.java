package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_점포정보변경이력_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyStoreInfoChangeHistoryNEW.Id.class)
public class SyStoreInfoChangeHistoryNEW {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "변경일자", length = 8)
    private String changeDateValue;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "변경전_점포코드", length = 10)
    private String change_StoreCode;

    @Column(name = "변경전_점포명", length = 100)
    private String change_StoreName;

    @Column(name = "변경전_운영시작일자", length = 8)
    private String change_StartDate;

    @Column(name = "변경전_운영종료일자", length = 8)
    private String change_EndDate;

    @Column(name = "변경전_우편번호", length = 7)
    private String change_ZipCode;

    @Column(name = "변경전_상세주소", length = 200)
    private String change_Detail;

    @Column(name = "변경전_세부주소", length = 200)
    private String change;

    @Column(name = "변경전_휴대폰", length = 20)
    private String change_Mobile;

    @Column(name = "변경전_전화번호", length = 30)
    private String change_PhoneNumber;

    @Column(name = "변경전_FAX", length = 30)
    private String change_FAX;

    @Column(name = "변경전_단축코드", length = 10)
    private String change_Code;

    @Column(name = "변경전_점포장코드", length = 10)
    private String change_StoreCode2;

    @Column(name = "변경전_순서")
    private Long change_SortOrder;

    @Column(name = "변경전_협회등록유무", length = 1)
    private String change_Registration;

    @Column(name = "변경전_협회번호", length = 50)
    private String change_Number;

    @Column(name = "변경전_협회지점명", length = 100)
    private String change_SubBranchName;

    @Column(name = "변경전_협회등록일", length = 8)
    private String change_Registration2;

    @Column(name = "변경전_협회말소일", length = 8)
    private String change2;

    @Column(name = "변경전_협회등록지점장코드", length = 10)
    private String change_RegistrationSubBranchCodeCode;

    @Column(name = "변경전_협회등록지점장명", length = 100)
    private String change_RegistrationSubBranchCodeName;

    @Column(name = "변경전_지역", length = 20)
    private String change3;

    @Column(name = "변경전_평수", length = 20)
    private String change4;

    @Column(name = "변경후_점포코드", length = 10)
    private String change_StoreCode3;

    @Column(name = "변경후_점포명", length = 100)
    private String change_StoreName2;

    @Column(name = "변경후_운영시작일자", length = 8)
    private String change_StartDate2;

    @Column(name = "변경후_운영종료일자", length = 8)
    private String change_EndDate2;

    @Column(name = "변경후_우편번호", length = 7)
    private String change_ZipCode2;

    @Column(name = "변경후_상세주소", length = 300)
    private String change_Detail2;

    @Column(name = "변경후_세부주소", length = 200)
    private String change5;

    @Column(name = "변경후_휴대폰", length = 20)
    private String change_Mobile2;

    @Column(name = "변경후_전화번호", length = 30)
    private String change_PhoneNumber2;

    @Column(name = "변경후_FAX", length = 30)
    private String change_FAX2;

    @Column(name = "변경후_단축코드", length = 10)
    private String change_Code2;

    @Column(name = "변경후_점포장코드", length = 10)
    private String change_StoreCode4;

    @Column(name = "변경후_순서")
    private Long change_SortOrder2;

    @Column(name = "변경후_협회등록유무", length = 1)
    private String change_Registration3;

    @Column(name = "변경후_협회번호", length = 50)
    private String change_Number2;

    @Column(name = "변경후_협회지점명", length = 100)
    private String change_SubBranchName2;

    @Column(name = "변경후_협회등록일", length = 8)
    private String change_Registration4;

    @Column(name = "변경후_협회말소일", length = 8)
    private String change6;

    @Column(name = "변경후_협회등록지점장코드", length = 10)
    private String change_RegistrationSubBranchCodeCode2;

    @Column(name = "변경후_협회등록지점장명", length = 50)
    private String change_RegistrationSubBranchCodeName2;

    @Column(name = "변경후_지역", length = 20)
    private String change7;

    @Column(name = "변경후_평수", length = 20)
    private String change8;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String storeCode;
        private String changeDateValue;
        private Long serialNumber;
    }
}