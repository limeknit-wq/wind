package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_점포정보변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyStoreInfoChangeHistory.Id.class)
public class SyStoreInfoChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "변경일자", length = 8)
    private String changeDateValue;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "변경전_부서코드", length = 10)
    private String change_Code;

    @Column(name = "변경전_사업장명", length = 50)
    private String change_BusinessName;

    @Column(name = "변경전_사업자번호", length = 15)
    private String change_BusinessNumber;

    @Column(name = "변경전_법인번호", length = 20)
    private String change_Number;

    @Column(name = "변경전_주소", length = 100)
    private String change;

    @Column(name = "변경전_우편번호", length = 6)
    private String change_ZipCode;

    @Column(name = "변경전_대표자명", length = 30)
    private String change_Name;

    @Column(name = "변경전_핸드폰번호", length = 20)
    private String change_Number2;

    @Column(name = "변경전_전화번호", length = 20)
    private String change_PhoneNumber;

    @Column(name = "변경전_팩스번호", length = 20)
    private String change_FaxNumber;

    @Column(name = "변경전_설립일_승인일", length = 8)
    private String change2;

    @Column(name = "변경전_수수료정산_사용권한", length = 1)
    private String change_CommissionSettlement;

    @Column(name = "변경전_신설일자_협회신고일", length = 8)
    private String change_DateValue_Declaration;

    @Column(name = "변경전_폐지일자_지점폐쇄일", length = 8)
    private String change_DateValue_SubBranchCode;

    @Column(name = "변경전_사용유무", length = 1)
    private String change3;

    @Column(name = "변경전_소득정산대상유무", length = 1)
    private String change_SettlementTarget;

    @Column(name = "변경전_점포현황표시여부", length = 1)
    private String change_StoreStatus2Yn;

    @Column(name = "변경전_지사등급", length = 5)
    private String change_BranchCodeGrade;

    @Column(name = "변경전_도입지사", length = 10)
    private String change_BranchCode;

    @Column(name = "변경전_협회등록지점장코드", columnDefinition = "nchar(10)")
    private String change_RegistrationSubBranchCodeCode;

    @Column(name = "변경전_협회등록지점장", length = 30)
    private String change_RegistrationSubBranchCode;

    @Column(name = "변경후_부서코드", length = 10)
    private String change_Code2;

    @Column(name = "변경후_사업장명", length = 50)
    private String change_BusinessName2;

    @Column(name = "변경후_사업자번호", length = 15)
    private String change_BusinessNumber2;

    @Column(name = "변경후_법인번호", length = 20)
    private String change_Number3;

    @Column(name = "변경후_주소", length = 100)
    private String change4;

    @Column(name = "변경후_우편번호", length = 6)
    private String change_ZipCode2;

    @Column(name = "변경후_대표자명", length = 30)
    private String change_Name2;

    @Column(name = "변경후_핸드폰번호", length = 20)
    private String change_Number4;

    @Column(name = "변경후_전화번호", length = 20)
    private String change_PhoneNumber2;

    @Column(name = "변경후_팩스번호", length = 20)
    private String change_FaxNumber2;

    @Column(name = "변경후_설립일_승인일", length = 8)
    private String change5;

    @Column(name = "변경후_수수료정산권한", length = 1)
    private String change_CommissionSettlement2;

    @Column(name = "변경후_신설일자_협회신고일", length = 8)
    private String change_DateValue_Declaration2;

    @Column(name = "변경후_폐지일자_지점폐쇄일", length = 8)
    private String change_DateValue_SubBranchCode2;

    @Column(name = "변경후_사용유무", length = 1)
    private String change6;

    @Column(name = "변경후_소득정산대상유무", length = 1)
    private String change_SettlementTarget2;

    @Column(name = "변경후_점포현황표시여부", length = 1)
    private String change_StoreStatus2Yn2;

    @Column(name = "변경후_지사등급", length = 5)
    private String change_BranchCodeGrade2;

    @Column(name = "변경후_도입지사", length = 10)
    private String change_BranchCode2;

    @Column(name = "변경후_협회등록지점장", length = 20)
    private String change_RegistrationSubBranchCode2;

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
        private String changeDateValue;
        private String storeCode;
        private Long serialNumber;
    }
}