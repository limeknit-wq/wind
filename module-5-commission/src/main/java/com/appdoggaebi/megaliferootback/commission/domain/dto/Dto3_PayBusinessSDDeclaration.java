package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_PayBusinessSDDeclaration {

    private Long serialNumber;               // ← PayBusinessSDDeclaration.serialNumber (Pay_사업소득신고.일련번호)
    private String payment;                  // ← PayBusinessSDDeclaration.payment (Pay_사업소득신고.지급년월)
    private String employeeCode;             // ← PayBusinessSDDeclaration.employeeCode (Pay_사업소득신고.사원코드)
    private String payment2;                 // ← PayBusinessSDDeclaration.payment2 (Pay_사업소득신고.지급년월일)
    private String Name;                     // ← PayBusinessSDDeclaration.Name (Pay_사업소득신고.소득자명)
    private String headquartersCode;         // ← PayBusinessSDDeclaration.headquartersCode (Pay_사업소득신고.본부)
    private String branchCode;               // ← PayBusinessSDDeclaration.branchCode (Pay_사업소득신고.지사)
    private String subBranchCode;            // ← PayBusinessSDDeclaration.subBranchCode (Pay_사업소득신고.지점)
    private String colUnnamed;               // ← PayBusinessSDDeclaration.colUnnamed (Pay_사업소득신고.내외국인)
    private String residentNumber;           // ← PayBusinessSDDeclaration.residentNumber (Pay_사업소득신고.주민번호)
    private String Rate;                     // ← PayBusinessSDDeclaration.Rate (Pay_사업소득신고.세율)
    private Long colUnnamed2;                // ← PayBusinessSDDeclaration.colUnnamed2 (Pay_사업소득신고.소득액)
    private Long incomeTax;                  // ← PayBusinessSDDeclaration.incomeTax (Pay_사업소득신고.소득세)
    private Long incomeTaxAlt;               // ← PayBusinessSDDeclaration.incomeTaxAlt (Pay_사업소득신고.지방소득세)
    private Long PaymentAmount;              // ← PayBusinessSDDeclaration.PaymentAmount (Pay_사업소득신고.차인지급액)
    private String registerEmployeeCode;     // ← PayBusinessSDDeclaration.registerEmployeeCode (Pay_사업소득신고.등록사원코드)
    private LocalDateTime registerDate;      // ← PayBusinessSDDeclaration.registerDate (Pay_사업소득신고.등록일자)
    private String modifyEmployeeCode;       // ← PayBusinessSDDeclaration.modifyEmployeeCode (Pay_사업소득신고.수정사원코드)
    private LocalDateTime modifyDate;        // ← PayBusinessSDDeclaration.modifyDate (Pay_사업소득신고.수정일자)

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
