package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import lombok.Data;

@Data
public class Dto0_ContractSGMaster {

    private String DateValue;                  // ← ContractSGMaster.DateValue (계약_수금마스터.수금반영일자)
    private String insuranceCompanyCode;      // ← ContractSGMaster.insuranceCompanyCode (계약_수금마스터.보험사코드)
    private String policyNumber;              // ← ContractSGMaster.policyNumber (계약_수금마스터.증권번호)
    private Long paymentInstallment;          // ← ContractSGMaster.paymentInstallment (계약_수금마스터.납입회차)
    private Integer Number;                   // ← ContractSGMaster.Number (계약_수금마스터.수금번호)
    private String colUnnamed;                // ← ContractSGMaster.colUnnamed (계약_수금마스터.최종월도)
    private String colUnnamed2;               // ← ContractSGMaster.colUnnamed2 (계약_수금마스터.최종입금일)
    private Long premiumAlt;                  // ← ContractSGMaster.depositPremium (계약_수금마스터.입금보험료)
    private String settlementBusinessCode;    // ← ContractSGMaster.settlementBusinessCode (계약_수금마스터.정산사업장코드)
    private String management;                // ← ContractSGMaster.management (계약_수금마스터.관리인사번)
    private String managementAgent;           // ← ContractSGMaster.managementAgent (계약_수금마스터.관리인사용인)
    private String managementEmployeeName;    // ← ContractSGMaster.managementEmployeeName (계약_수금마스터.관리인사원명)
    private String colUnnamed3;               // ← ContractSGMaster.colUnnamed3 (계약_수금마스터.모집인사번)
    private String Agent;                     // ← ContractSGMaster.Agent (계약_수금마스터.모집인사용인)
    private String EmployeeName;              // ← ContractSGMaster.EmployeeName (계약_수금마스터.모집인사원명)
    private String colUnnamed4;               // ← ContractSGMaster.colUnnamed4 (계약_수금마스터.수금인사번)
    private String Agent2;                    // ← ContractSGMaster.Agent2 (계약_수금마스터.수금인사용인)
    private String EmployeeName2;             // ← ContractSGMaster.EmployeeName2 (계약_수금마스터.수금인사원명)
    private String contractDate;              // ← ContractSGMaster.contractDate (계약_수금마스터.계약일자)
    private String contractorName;            // ← ContractSGMaster.contractorName (계약_수금마스터.계약자명)
    private String contractor;                // ← ContractSGMaster.contractor (계약_수금마스터.계약자연락처)
    private Long premium;                     // ← ContractSGMaster.premium (계약_수금마스터.보험료)
    private String transferDate;              // ← ContractSGMaster.transferDate (계약_수금마스터.이체일자)
    private String collectionMethod;          // ← ContractSGMaster.collectionMethod (계약_수금마스터.수금방법)
    private String Status;                    // ← ContractSGMaster.Status (계약_수금마스터.수금상태)
    private String contractStatus;            // ← ContractSGMaster.contractStatus (계약_수금마스터.계약상태)
    private String insurerContractStatus;     // ← ContractSGMaster.insurerContractStatus (계약_수금마스터.원수사계약상태)
    private String paymentMethod;             // ← ContractSGMaster.paymentMethod (계약_수금마스터.납입방법)
    private String ContractType;              // ← ContractSGMaster.ContractType (계약_수금마스터.모집기관_계약구분)
    private String ProcessingCategory;        // ← ContractSGMaster.ProcessingCategory (계약_수금마스터.최종반영처리구분)
    private Integer overdue;                  // ← ContractSGMaster.overdue (계약_수금마스터.연체일수)
    private Integer closingId;                // ← ContractSGMaster.closingId (계약_수금마스터.마감아이디)
    private Integer manualRegistration;       // ← ContractSGMaster.manualRegistration (계약_수금마스터.수기등록)
    private Long serialNumber;                // ← ContractSGMaster.serialNumber (계약_수금마스터.일련번호)

    public Dto0_ContractSGMaster(ContractSGMaster entity) {
        this.DateValue = entity.getDateValue();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.paymentInstallment = entity.getPaymentInstallment();
        this.Number = entity.getNumber();
        this.colUnnamed = entity.getColUnnamed();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.premiumAlt = entity.getDepositPremium();
        this.settlementBusinessCode = entity.getSettlementBusinessCode();
        this.management = entity.getManagement();
        this.managementAgent = entity.getManagementAgent();
        this.managementEmployeeName = entity.getManagementEmployeeName();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.Agent = entity.getAgent();
        this.EmployeeName = entity.getEmployeeName();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.Agent2 = entity.getAgent2();
        this.EmployeeName2 = entity.getEmployeeName2();
        this.contractDate = entity.getContractDate();
        this.contractorName = entity.getContractorName();
        this.contractor = entity.getContractor();
        this.premium = entity.getPremium();
        this.transferDate = entity.getTransferDate();
        this.collectionMethod = entity.getCollectionMethod();
        this.Status = entity.getStatus();
        this.contractStatus = entity.getContractStatus();
        this.insurerContractStatus = entity.getInsurerContractStatus();
        this.paymentMethod = entity.getPaymentMethod();
        this.ContractType = entity.getContractType();
        this.ProcessingCategory = entity.getProcessingCategory();
        this.overdue = entity.getOverdue();
        this.closingId = entity.getClosingId();
        this.manualRegistration = entity.getManualRegistration();
        this.serialNumber = entity.getSerialNumber();
    }
}
