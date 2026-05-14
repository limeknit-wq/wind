package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto1_CashStatement {

    private Long serialNumber;
    private String cashMonth;           // ← colUnnamed (시재년월)
    private String storeCode;           // ← storeCode (점포코드) — enrichment용
    private String businessUnitName;    // ← [enrichment] 점포마스터.점포명
    private String bankbookCode;        // ← Code (통장코드)
    private String accountSubject;      // ← colUnnamed2 (계정과목)
    private String transactionDate;     // ← transaction (거래일시)
    private Long withdrawalAmount;      // ← Amount (출금액)
    private Long depositAmount;         // ← Amount2 (입금액)
    private Long balance;               // ← colUnnamed3 (잔액)
    private String requester;           // ← colUnnamed4 (의뢰인)
    private String counterAccountNumber;// ← AccountNumber (상대계좌번호)
    private String counterBank;         // ← Bank (상대은행)
    private String transactionType;     // ← transactionCategory (거래구분)
    private String content;             // ← content (내용)
    private String voucherSelect;       // ← colUnnamed5 (증빙)
    private String vendorName;          // ← transactionName (거래처명)
    private String fileAttachment;      // ← fileName (파일명)
    private String registerEmployeeCode;
    private LocalDateTime registerDate;

    public Dto1_CashStatement(CashStatementBankTransactionDetail2 entity) {
        this.serialNumber = entity.getSerialNumber();
        this.cashMonth = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
        this.bankbookCode = entity.getCode();
        this.accountSubject = entity.getColUnnamed2();
        this.transactionDate = entity.getTransaction();
        this.withdrawalAmount = entity.getAmount();
        this.depositAmount = entity.getAmount2();
        this.balance = entity.getColUnnamed3();
        this.requester = entity.getColUnnamed4();
        this.counterAccountNumber = entity.getAccountNumber();
        this.counterBank = entity.getBank();
        this.transactionType = entity.getTransactionCategory();
        this.content = entity.getContent();
        this.voucherSelect = entity.getColUnnamed5();
        this.vendorName = entity.getTransactionName();
        this.fileAttachment = entity.getFileName();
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
        private String paymentMonth;        // ← colUnnamed (결재년월)
        private String storeCode;
        private String businessUnitName;    // ← [enrichment]
        private String usageDate;           // ← dateValue (사용일자)
        private String accountSubject;      // ← colUnnamed2 (계정과목)
        private String vendorName;          // ← transactionName (거래처명)
        private Long usageAmount;           // ← amount (사용금액)
        private String summary;             // ← colUnnamed3 (적요)
        private String cardNumber;          // ← number (카드번호)
        private String registerEmployeeCode;
        private LocalDateTime registerDate;

        public Etc(CashStatementEtcTransactionDetail2 entity) {
            this.serialNumber = entity.getSerialNumber();
            this.paymentMonth = entity.getColUnnamed();
            this.storeCode = entity.getStoreCode();
            this.usageDate = entity.getDateValue();
            this.accountSubject = entity.getColUnnamed2();
            this.vendorName = entity.getTransactionName();
            this.usageAmount = entity.getAmount();
            this.summary = entity.getColUnnamed3();
            this.cardNumber = entity.getNumber();
            this.registerEmployeeCode = entity.getRegisterEmployeeCode();
            this.registerDate = entity.getRegisterDate();
        }
    }
}
