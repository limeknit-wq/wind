package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto0_PaySettlementOCh {

    private String performanceMonth;
    private String storeCode;
    private Long serialNumber;
    private String policyNumber;
    private Integer installment;
    private String insuranceCompanyCode;
    private String contractManager;
    private String contractTypeInfo;
    private String contractDetailInfo;
    private BigDecimal amount;
    private String remarks;
    private String modifier;
    private LocalDateTime modifyDate;
    private String registrar;
    private LocalDateTime registerDate;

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
