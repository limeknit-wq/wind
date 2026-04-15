package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoCashStatement {

    private Long serialNumber;
    private String colUnnamed;
    private String storeCode;
    private String code;
    private String colUnnamed2;
    private String transaction;
    private Long amount;
    private Long amount2;
    private Long colUnnamed3;
    private String colUnnamed4;
    private String accountNumber;
    private String bank;
    private String transactionCategory;
    private String content;
    private String colUnnamed5;
    private String transactionName;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;

    public DtoCashStatement(CashStatementBankTransactionDetail2 entity) {
        this.serialNumber = entity.getSerialNumber();
        this.colUnnamed = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
        this.code = entity.getCode();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.transaction = entity.getTransaction();
        this.amount = entity.getAmount();
        this.amount2 = entity.getAmount2();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.accountNumber = entity.getAccountNumber();
        this.bank = entity.getBank();
        this.transactionCategory = entity.getTransactionCategory();
        this.content = entity.getContent();
        this.colUnnamed5 = entity.getColUnnamed5();
        this.transactionName = entity.getTransactionName();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
    }
}
