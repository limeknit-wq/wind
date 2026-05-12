package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import lombok.Data;

@Data
public class Dto0_ContractMasterEndorsement {

    private Integer seq;                    // ContractMasterEndorsement.seq
    private Integer contractCode;            // ContractMasterEndorsement.contractCode
    private String policyNumber;             // ContractMasterEndorsement.policyNumber
    private String insuranceCompanyCode;     // ContractMasterEndorsement.insuranceCompanyCode
    private String endorsementType;          // ContractMasterEndorsement.endorsementType
    private String endorsementDate;          // ContractMasterEndorsement.endorsementDate
    private Long modifiedPremium;            // ContractMasterEndorsement.modifiedPremium
    private Long differencePremium;          // ContractMasterEndorsement.differencePremium
    private Long previousPremium;            // ContractMasterEndorsement.previousPremium
    private Long modifiedConversion;         // ContractMasterEndorsement.modifiedConversion
    private Long differenceConversion;       // ContractMasterEndorsement.differenceConversion
    private Long previousConversion;         // ContractMasterEndorsement.previousConversion
    private String remarks;                  // ContractMasterEndorsement.remarks
    private String worker;                   // ContractMasterEndorsement.worker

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
