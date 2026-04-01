package com.appdoggaebi.megaliferootback.auto.domain.dto;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import lombok.Data;

@Data
public class DtoAutoEndorsement {

    private Long contractNumber;
    private Integer seq;
    private String insuranceCompanyCode;
    private String DateValue;
    private String policyNumber;
    private String endorsementType;
    private Long premium;
    private Long Amount;
    private String vehicleReplacement;
    private String Change;
    private String Change2;
    private String etc;

    public DtoAutoEndorsement(AutoEndorsement entity) {
        this.contractNumber = entity.getContractNumber();
        this.seq = entity.getSeq();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.DateValue = entity.getDateValue();
        this.policyNumber = entity.getPolicyNumber();
        this.endorsementType = entity.getEndorsementType();
        this.premium = entity.getPremium();
        this.Amount = entity.getAmount();
        this.vehicleReplacement = entity.getVehicleReplacement();
        this.Change = entity.getChange();
        this.Change2 = entity.getChange2();
        this.etc = entity.getEtc();
    }
}
