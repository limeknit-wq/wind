package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import lombok.Data;

@Data
public class Dto1_DeclarationTaxGSS {

    private Long serialNumber;
    private String confirmedMonth;          // ← colUnnamed (확정년월)
    private String storeCode;
    private String category;
    private String writeDate;
    private String number;
    private String issueDateValue;
    private String dateValue;
    private String businessRegistrationNumber;
    private String businessNumber;
    private String supplierName;
    private String supplierRepresentative;
    private String supplierAddress;
    private String buyerBusinessRegistrationNumber;
    private String buyerBusinessNumber;
    private String buyerName;
    private String buyerRepresentative;
    private String buyerAddress;
    private Long totalAmount;
    private Long supplyPrice;
    private Long taxAmount;
    private String taxClassification;
    private String taxKind;
    private String issueType;
    private String remarks;
    private String category2;
    private String itemDate;
    private String itemName;
    private String itemSpec;
    private Integer itemQuantity;
    private Long itemUnitPrice;
    private Long itemSupplyPrice;
    private Long itemTaxAmount;
    private String itemRemarks;

    // SAZ 컬럼 매핑: 공급자_이메일, 공급받는자_이메일1, 공급받는자_이메일2
    private String email;              // 공급자.이메일 | HJDeclarationTaxGSS.Email
    private String email1;             // 공급받는자.이메일1 | HJDeclarationTaxGSS.Email1
    private String email2;             // 공급받는자.이메일2 | HJDeclarationTaxGSS.Email2

    // enrichment
    private String businessUnitName;   // 사업단명 | StoreMaster.storeName

    public Dto1_DeclarationTaxGSS(HJDeclarationTaxGSS entity) {
        this.serialNumber = entity.getSerialNumber();
        this.confirmedMonth = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
        this.category = entity.getCategory();
        this.writeDate = entity.getWriteDate();
        this.number = entity.getNumber();
        this.issueDateValue = entity.getIssueDateValue();
        this.dateValue = entity.getDateValue();
        this.businessRegistrationNumber = entity.getBusinessRegistrationNumber();
        this.businessNumber = entity.getBusinessNumber();
        this.supplierName = entity.getColUnnamed2();
        this.supplierRepresentative = entity.getName();
        this.supplierAddress = entity.getColUnnamed3();
        this.buyerBusinessRegistrationNumber = entity.getBusinessRegistrationNumber2();
        this.buyerBusinessNumber = entity.getBusinessNumber2();
        this.buyerName = entity.getColUnnamed4();
        this.buyerRepresentative = entity.getName2();
        this.buyerAddress = entity.getColUnnamed5();
        this.totalAmount = entity.getTotalAmount();
        this.supplyPrice = entity.getColUnnamed6();
        this.taxAmount = entity.getColUnnamed7();
        this.taxClassification = entity.getTaxClassification();
        this.taxKind = entity.getTaxKind();
        this.issueType = entity.getIssueType();
        this.remarks = entity.getRemarks();
        this.category2 = entity.getCategory2();
        this.itemDate = entity.getDateValue2();
        this.itemName = entity.getName3();
        this.itemSpec = entity.getColUnnamed8();
        this.itemQuantity = entity.getColUnnamed9();
        this.itemUnitPrice = entity.getColUnnamed10();
        this.itemSupplyPrice = entity.getColUnnamed11();
        this.itemTaxAmount = entity.getColUnnamed12();
        this.itemRemarks = entity.getRemarksAlt();
        this.email = entity.getEmail();
        this.email1 = entity.getEmail1();
        this.email2 = entity.getEmail2();
    }
}
