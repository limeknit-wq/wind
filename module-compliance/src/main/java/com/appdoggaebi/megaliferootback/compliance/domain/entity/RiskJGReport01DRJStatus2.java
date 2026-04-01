package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_01_대리점현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport01DRJStatus2.Id.class)
public class RiskJGReport01DRJStatus2 {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사업단명", length = 100)
    private String businessUnitName;

    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @Column(name = "지역", length = 20)
    private String colUnnamed;

    @Column(name = "지역코드", length = 2)
    private String Code;

    @Column(name = "주소", length = 200)
    private String colUnnamed2;

    @Column(name = "연락처", length = 30)
    private String colUnnamed3;

    @Column(name = "관리책임자", length = 30)
    private String management;

    @Column(name = "책임자생년월일", length = 10)
    private String BirthDate;

    @Column(name = "소속설계사수")
    private Integer colUnnamed4;

    @Column(name = "유자격자수")
    private Integer Qualification;

    @Column(name = "협회등록구분", length = 20)
    private String RegistrationCategory;

    @Column(name = "협회신고일", length = 10)
    private String Declaration;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "대표자", length = 50)
    private String colUnnamed5;

    @Column(name = "TM영업여부", length = 1)
    private String tMYn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String storeCode;
    }
}