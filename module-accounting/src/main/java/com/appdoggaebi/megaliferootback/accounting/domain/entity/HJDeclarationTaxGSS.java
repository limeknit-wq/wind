package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "확정신고_세금계산서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HJDeclarationTaxGSS.Id.class)
public class HJDeclarationTaxGSS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "확정년월", length = 6)
    private String colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "계산서구분", length = 10)
    private String Category;

    @Column(name = "작성일자", length = 10)
    private String writeDate;

    @Column(name = "승인번호", length = 50)
    private String Number;

    @Column(name = "발급일자", length = 10)
    private String issueDateValue;

    @Column(name = "전송일자", length = 10)
    private String DateValue;

    @Column(name = "공급자사업자등록번호", length = 30)
    private String BusinessRegistrationNumber;

    @Column(name = "공급자_종사업장번호", length = 30)
    private String BusinessNumber;

    @Column(name = "공급자_상호", length = 100)
    private String colUnnamed2;

    @Column(name = "공급자_대표자명", length = 50)
    private String Name;

    @Column(name = "공급자_주소", length = 200)
    private String colUnnamed3;

    @Column(name = "공급받는자사업자등록번호", length = 30)
    private String BusinessRegistrationNumber2;

    @Column(name = "공급받는자_종사업장번호", length = 30)
    private String BusinessNumber2;

    @Column(name = "공급받는자_상호", length = 30)
    private String colUnnamed4;

    @Column(name = "공급받는자_대표자명", length = 30)
    private String Name2;

    @Column(name = "공급받는자_주소", length = 200)
    private String colUnnamed5;

    @Column(name = "합계금액")
    private Long totalAmount;

    @Column(name = "공급가액")
    private Long colUnnamed6;

    @Column(name = "세액")
    private Long colUnnamed7;

    @Column(name = "전자세금계산서분류", length = 50)
    private String TaxClassification;

    @Column(name = "전자세금계산서종류", length = 50)
    private String TaxKind;

    @Column(name = "발급유형", length = 50)
    private String issueType;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "영수청구구분", length = 30)
    private String Category2;

    @Column(name = "공급자_이메일", length = 50)
    private String Email;

    @Column(name = "공급받는자_이메일1", length = 50)
    private String Email1;

    @Column(name = "공급받는자_이메일2", length = 50)
    private String Email2;

    @Column(name = "품목일자", length = 10)
    private String DateValue2;

    @Column(name = "품목명", length = 100)
    private String Name3;

    @Column(name = "품목규격", length = 50)
    private String colUnnamed8;

    @Column(name = "품목수량")
    private Integer colUnnamed9;

    @Column(name = "품목단가")
    private Long colUnnamed10;

    @Column(name = "품목공급가액")
    private Long colUnnamed11;

    @Column(name = "품목세액")
    private Long colUnnamed12;

    @Column(name = "품목비고", length = 200)
    private String remarksAlt;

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
        private Long serialNumber;
        private String colUnnamed;
    }
}