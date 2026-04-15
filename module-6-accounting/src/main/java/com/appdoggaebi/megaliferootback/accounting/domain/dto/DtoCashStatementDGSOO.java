package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class DtoCashStatementDGSOO {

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

    public DtoCashStatementDGSOO(CashStatementDGSOO entity) {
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
