package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationGSS;
import lombok.Data;

@Data
public class Dto1_DeclarationGSS {

    private Long serialNumber;
    private String colUnnamed;
    private String storeCode;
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
    private String taxClassification;
    private String taxKind;
    private String issueType;
    private String remarks;
    private String category;
    private String itemDate;
    private String itemName;
    private String itemSpec;
    private Integer itemQuantity;
    private Long itemUnitPrice;
    private Long itemSupplyPrice;
    private String itemRemarks;

    public Dto1_DeclarationGSS(HJDeclarationGSS entity) {
        this.serialNumber = entity.getSerialNumber();
        this.colUnnamed = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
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
        this.taxClassification = entity.getTaxClassification();
        this.taxKind = entity.getTaxKind();
        this.issueType = entity.getIssueType();
        this.remarks = entity.getRemarks();
        this.category = entity.getCategory();
        this.itemDate = entity.getDateValue2();
        this.itemName = entity.getName3();
        this.itemSpec = entity.getColUnnamed7();
        this.itemQuantity = entity.getColUnnamed8();
        this.itemUnitPrice = entity.getColUnnamed9();
        this.itemSupplyPrice = entity.getColUnnamed10();
        this.itemRemarks = entity.getRemarksAlt();
    }
}
