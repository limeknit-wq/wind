package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 자금일보 통합 DTO
 * - 메인: 은행거래내역 (Bank)
 * - DGSOO: 대근수 (inner class)
 * - Etc: 기타거래내역 (inner class)
 */
@Data
public class Dto1_CashStatement {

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

    public Dto1_CashStatement(CashStatementBankTransactionDetail2 entity) {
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

    @Data
    public static class DGSOO {
        private String performanceMonth;
        private String storeCode;
        private Long colUnnamed;
        private Long colUnnamed2;
        private Long colUnnamed3;
        private Long business;
        private BigDecimal businessRate;
        private Long colUnnamed4;
        private BigDecimal rate;
        private Long salesManagement;
        private BigDecimal salesManagementRate;
        private Long profitLoss2;
        private Long colUnnamed5;

        public DGSOO(CashStatementDGSOO entity) {
            this.performanceMonth = entity.getPerformanceMonth();
            this.storeCode = entity.getStoreCode();
            this.colUnnamed = entity.getColUnnamed();
            this.colUnnamed2 = entity.getColUnnamed2();
            this.colUnnamed3 = entity.getColUnnamed3();
            this.business = entity.getBusiness();
            this.businessRate = entity.getBusiness_Rate();
            this.colUnnamed4 = entity.getColUnnamed4();
            this.rate = entity.getRate();
            this.salesManagement = entity.getSalesManagement();
            this.salesManagementRate = entity.getSalesManagement_Rate();
            this.profitLoss2 = entity.getProfitLoss2();
            this.colUnnamed5 = entity.getColUnnamed5();
        }
    }

    @Data
    public static class Etc {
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

        public Etc(CashStatementEtcTransactionDetail2 entity) {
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
}
