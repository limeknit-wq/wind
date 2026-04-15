package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoCashStatementEtc {

    private Long serialNumber;
    private String colUnnamed;
    private String storeCode;
    private String dateValue;
    private String colUnnamed2;
    private String transactionName;
    private Long amount;
    private String colUnnamed3;
    private String number;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;

    public DtoCashStatementEtc(CashStatementEtcTransactionDetail2 entity) {
        this.serialNumber = entity.getSerialNumber();
        this.colUnnamed = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
        this.dateValue = entity.getDateValue();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.transactionName = entity.getTransactionName();
        this.amount = entity.getAmount();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.number = entity.getNumber();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
    }
}
