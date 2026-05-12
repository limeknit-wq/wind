package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto5_SeizureManagement {

    private String baseMonth;
    private String employeeCode;
    private String caseNumber;
    private Integer seizureSerialNumber;
    private String receptionDate;
    private Long claimAmount;
    private String seizureStatus;
    private String seizureType;
    private Long monthlyFixedTargetAmount;
    private Long currentMonthDeductPayment;
    private Long seizureCumulative;
    private Long seizureBalance;
    private String releaseDate;
    private String paymentDate2;
    private Long paymentAmount2;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    // Employee JOIN field
    private String employeeName;

    public Dto5_SeizureManagement(AccountingExternalBondSeizureManagement entity) {
        this.baseMonth = entity.getBaseMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.caseNumber = entity.getCaseNumber();
        this.seizureSerialNumber = entity.getSeizureSerialNumber();
        this.receptionDate = entity.getReceptionDate();
        this.claimAmount = entity.getClaimAmount();
        this.seizureStatus = entity.getSeizureStatus();
        this.seizureType = entity.getSeizureType();
        this.monthlyFixedTargetAmount = entity.getMonthlyFixedTargetAmount();
        this.currentMonthDeductPayment = entity.getCurrentMonthDeductPayment();
        this.seizureCumulative = entity.getSeizureCumulative();
        this.seizureBalance = entity.getSeizureBalance();
        this.releaseDate = entity.getReleaseDate();
        this.paymentDate2 = entity.getPaymentDate2();
        this.paymentAmount2 = entity.getPaymentAmount2();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }

    public Dto5_SeizureManagement(AccountingExternalBondSeizureManagement entity, String employeeName) {
        this(entity);
        this.employeeName = employeeName;
    }
}
