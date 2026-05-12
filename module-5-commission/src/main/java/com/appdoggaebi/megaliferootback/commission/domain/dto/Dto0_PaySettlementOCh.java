package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto0_PaySettlementOCh {

    private String performanceMonth;         // ← PaySettlementOCh.performanceMonth (Pay_정산월초.업적년월)
    private String storeCode;                // ← PaySettlementOCh.storeCode (Pay_정산월초.점포코드)
    private Long serialNumber;               // ← PaySettlementOCh.serialNumber (Pay_정산월초.일련번호)
    private String policyNumber;             // ← PaySettlementOCh.policyNumber (Pay_정산월초.증권번호)
    private Integer installment;             // ← PaySettlementOCh.installment (Pay_정산월초.회차)
    private String insuranceCompanyCode;     // ← PaySettlementOCh.insuranceCompanyCode (Pay_정산월초.보험사코드)
    private String contractManager;          // ← PaySettlementOCh.contractManager (Pay_정산월초.계약관리자)
    private String contractTypeInfo;         // ← PaySettlementOCh.contractTypeInfo (Pay_정산월초.계약구분정보)
    private String contractDetailInfo;       // ← PaySettlementOCh.contractDetailInfo (Pay_정산월초.계약상세정보)
    private BigDecimal amount;               // ← PaySettlementOCh.amount (Pay_정산월초.금액)
    private String remarks;                  // ← PaySettlementOCh.remarks (Pay_정산월초.비고)
    private String modifier;                 // ← PaySettlementOCh.modifier (Pay_정산월초.수정자)
    private LocalDateTime modifyDate;        // ← PaySettlementOCh.modifyDate (Pay_정산월초.수정일자)
    private String registrar;                // ← PaySettlementOCh.registrar (Pay_정산월초.등록자)
    private LocalDateTime registerDate;      // ← PaySettlementOCh.registerDate (Pay_정산월초.등록일자)

    public Dto0_PaySettlementOCh(PaySettlementOCh entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.storeCode = entity.getStoreCode();
        this.serialNumber = entity.getSerialNumber();
        this.policyNumber = entity.getPolicyNumber();
        this.installment = entity.getInstallment();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.contractManager = entity.getContractManager();
        this.contractTypeInfo = entity.getContractTypeInfo();
        this.contractDetailInfo = entity.getContractDetailInfo();
        this.amount = entity.getAmount();
        this.remarks = entity.getRemarks();
        this.modifier = entity.getModifier();
        this.modifyDate = entity.getModifyDate();
        this.registrar = entity.getRegistrar();
        this.registerDate = entity.getRegisterDate();
    }
}
