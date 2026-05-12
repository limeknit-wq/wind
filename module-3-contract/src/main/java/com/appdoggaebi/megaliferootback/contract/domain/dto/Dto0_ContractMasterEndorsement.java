package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import lombok.Data;

@Data
public class Dto0_ContractMasterEndorsement {

    private Integer seq;                    // ← ContractMasterEndorsement.seq (계약마스터_배서_GA.SEQ)
    private Integer contractCode;            // ← ContractMasterEndorsement.contractCode (계약마스터_배서_GA.계약코드)
    private String policyNumber;             // ← ContractMasterEndorsement.policyNumber (계약마스터_배서_GA.증권번호)
    private String insuranceCompanyCode;     // ← ContractMasterEndorsement.insuranceCompanyCode (계약마스터_배서_GA.보험사코드)
    private String endorsementType;          // ← ContractMasterEndorsement.endorsementType (계약마스터_배서_GA.배서구분)
    private String endorsementDate;          // ← ContractMasterEndorsement.endorsementDate (계약마스터_배서_GA.배서일자)
    private Long modifiedPremium;            // ← ContractMasterEndorsement.modifiedPremium (계약마스터_배서_GA.수정보험료)
    private Long differencePremium;          // ← ContractMasterEndorsement.differencePremium (계약마스터_배서_GA.차이보험료)
    private Long previousPremium;            // ← ContractMasterEndorsement.previousPremium (계약마스터_배서_GA.이전보험료)
    private Long modifiedConversion;         // ← ContractMasterEndorsement.modifiedConversion (계약마스터_배서_GA.수정환산)
    private Long differenceConversion;       // ← ContractMasterEndorsement.differenceConversion (계약마스터_배서_GA.차이환산)
    private Long previousConversion;         // ← ContractMasterEndorsement.previousConversion (계약마스터_배서_GA.이전환산)
    private String remarks;                  // ← ContractMasterEndorsement.remarks (계약마스터_배서_GA.비고)
    private String worker;                   // ← ContractMasterEndorsement.worker (계약마스터_배서_GA.작업자)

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
