package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_PayBusinessSDDeclaration {

    private Long serialNumber;
    private String payment;
    private String employeeCode;
    private String payment2;
    private String Name;
    private String headquartersCode;
    private String branchCode;
    private String subBranchCode;
    private String colUnnamed;
    private String residentNumber;
    private String Rate;
    private Long colUnnamed2;
    private Long incomeTax;
    private Long incomeTaxAlt;
    private Long PaymentAmount;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    public Dto3_PayBusinessSDDeclaration(PayBusinessSDDeclaration entity) {
        this.serialNumber = entity.getSerialNumber();
        this.payment = entity.getPayment();
        this.employeeCode = entity.getEmployeeCode();
        this.payment2 = entity.getPayment2();
        this.Name = entity.getName();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.colUnnamed = entity.getColUnnamed();
        this.residentNumber = entity.getResidentNumber();
        this.Rate = entity.getRate();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.incomeTax = entity.getIncomeTax();
        this.incomeTaxAlt = entity.getIncomeTaxAlt();
        this.PaymentAmount = entity.getPaymentAmount();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }
}
