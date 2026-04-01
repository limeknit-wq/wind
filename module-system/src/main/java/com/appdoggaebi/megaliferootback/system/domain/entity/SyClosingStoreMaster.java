package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_마감_점포마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyClosingStoreMaster.Id.class)
public class SyClosingStoreMaster {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포명", length = 80)
    private String storeName;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "점포레벨", length = 10)
    private String store;

    @Column(name = "사업단명", length = 100)
    private String businessUnitName;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "본부명", length = 100)
    private String headquartersName;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "센터명", length = 100)
    private String Name;

    @Column(name = "센터", length = 10)
    private String colUnnamed;

    @Column(name = "팀명", length = 100)
    private String teamName;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "주소", length = 450)
    private String colUnnamed2;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "팩스번호", length = 20)
    private String faxNumber;

    @Column(name = "시작년월", length = 6)
    private String colUnnamed3;

    @Column(name = "종료년월", length = 6)
    private String colUnnamed4;

    @Column(name = "개설일자", length = 8)
    private String openDate;

    @Column(name = "폐쇄일자", length = 8)
    private String DateValue;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "협회등록지점장코드", length = 10)
    private String RegistrationSubBranchCodeCode;

    @Column(name = "협회등록지점장명", length = 80)
    private String RegistrationSubBranchCodeName;

    @Column(name = "협회신고구분", length = 10)
    private String DeclarationCategory;

    @Column(name = "협회신고일", length = 8)
    private String Declaration;

    @Column(name = "협회지점번호", length = 10)
    private String SubBranchCodeNumber;

    @Column(name = "협회폐쇄일", length = 8)
    private String colUnnamed5;

    @Column(name = "지역코드", length = 10)
    private String Code;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
    }
}