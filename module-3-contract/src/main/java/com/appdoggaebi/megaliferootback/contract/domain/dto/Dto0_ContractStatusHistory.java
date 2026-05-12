package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import lombok.Data;

@Data
public class Dto0_ContractStatusHistory {

    private String insuranceCompanyCode;       // ← ContractStatusHistory.insuranceCompanyCode (계약상태이력.보험사코드)
    private String policyNumber;               // ← ContractStatusHistory.policyNumber (계약상태이력.증권번호)
    private Long serialNumber;                 // ← ContractStatusHistory.serialNumber (계약상태이력.일련번호)
    private String startDate;                  // ← ContractStatusHistory.startDate (계약상태이력.시작일자)
    private String endDate;                    // ← ContractStatusHistory.endDate (계약상태이력.종료일자)
    private String productCode;                // ← ContractStatusHistory.productCode (계약상태이력.상품코드)
    private Integer installment;               // ← ContractStatusHistory.installment (계약상태이력.회차)
    private String contractStatus;             // ← ContractStatusHistory.contractStatus (계약상태이력.계약상태)
    private String contractDetailStatus;       // ← ContractStatusHistory.contractDetailStatus (계약상태이력.계약상세상태)
    private Long paidPremium;                  // ← ContractStatusHistory.paidPremium (계약상태이력.납입보험료)
    private Long actualPaidPremium;            // ← ContractStatusHistory.actualPaidPremium (계약상태이력.실납입보험료)
    private Long insurerConvertedP1stYear;     // ← ContractStatusHistory.insurerConvertedP1stYear (계약상태이력.보험사환산P_1차년도)
    private Long insurerConvertedP2ndYear;     // ← ContractStatusHistory.insurerConvertedP2ndYear (계약상태이력.보험사환산P_2차년도)
    private Long insurerConvertedP3rdYear;     // ← ContractStatusHistory.insurerConvertedP3rdYear (계약상태이력.보험사환산P_3차년도)
    private Long convertedP1stYear;            // ← ContractStatusHistory.convertedP1stYear (계약상태이력.환산P_1차년도)
    private Long convertedP2ndYear;            // ← ContractStatusHistory.convertedP2ndYear (계약상태이력.환산P_2차년도)
    private Long convertedP3rdYear;            // ← ContractStatusHistory.convertedP3rdYear (계약상태이력.환산P_3차년도)
    private Long mc1stYear;                    // ← ContractStatusHistory.mc1stYear (계약상태이력.MC_1차년도)
    private Long mc2ndYear;                    // ← ContractStatusHistory.mc2ndYear (계약상태이력.MC_2차년도)
    private Long mc3rdYear;                    // ← ContractStatusHistory.mc3rdYear (계약상태이력.MC_3차년도)
    private String changeType;                 // ← ContractStatusHistory.changeType (계약상태이력.변경구분)
    private String contractStatusInsurer;      // ← ContractStatusHistory.contractStatusInsurer (계약상태이력.계약상태_원수사)
    private String remarks;                    // ← ContractStatusHistory.remarks (계약상태이력.비고)
    private Integer closingId;                 // ← ContractStatusHistory.closingId (계약상태이력.마감아이디)

    public Dto0_ContractStatusHistory(ContractStatusHistory entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.serialNumber = entity.getSerialNumber();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.productCode = entity.getProductCode();
        this.installment = entity.getInstallment();
        this.contractStatus = entity.getContractStatus();
        this.contractDetailStatus = entity.getContractDetailStatus();
        this.paidPremium = entity.getPaidPremium();
        this.actualPaidPremium = entity.getActualPaidPremium();
        this.insurerConvertedP1stYear = entity.getInsurerConvertedP1stYear();
        this.insurerConvertedP2ndYear = entity.getInsurerConvertedP2ndYear();
        this.insurerConvertedP3rdYear = entity.getInsurerConvertedP3rdYear();
        this.convertedP1stYear = entity.getConvertedP1stYear();
        this.convertedP2ndYear = entity.getConvertedP2ndYear();
        this.convertedP3rdYear = entity.getConvertedP3rdYear();
        this.mc1stYear = entity.getMc1stYear();
        this.mc2ndYear = entity.getMc2ndYear();
        this.mc3rdYear = entity.getMc3rdYear();
        this.changeType = entity.getChangeType();
        this.contractStatusInsurer = entity.getContractStatusInsurer();
        this.remarks = entity.getRemarks();
        this.closingId = entity.getClosingId();
    }
}
