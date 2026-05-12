package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import lombok.Data;

@Data
public class Dto0_ContractMasterEndorsement {

    private Integer seq;
    private Integer contractCode;
    private String policyNumber;
    private String insuranceCompanyCode;
    private String endorsementType;
    private String endorsementDate;
    private Long modifiedPremium;
    private Long differencePremium;
    private Long previousPremium;
    private Long modifiedConversion;
    private Long differenceConversion;
    private Long previousConversion;
    private String remarks;
    private String worker;

    public Dto0_ContractMasterEndorsement(ContractMasterEndorsement entity) {
        this.seq = entity.getSeq();
        this.contractCode = entity.getContractCode();
        this.policyNumber = entity.getPolicyNumber();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.endorsementType = entity.getEndorsementType();
        this.endorsementDate = entity.getEndorsementDate();
        this.modifiedPremium = entity.getModifiedPremium();
        this.differencePremium = entity.getDifferencePremium();
        this.previousPremium = entity.getPreviousPremium();
        this.modifiedConversion = entity.getModifiedConversion();
        this.differenceConversion = entity.getDifferenceConversion();
        this.previousConversion = entity.getPreviousConversion();
        this.remarks = entity.getRemarks();
        this.worker = entity.getWorker();
    }
}
