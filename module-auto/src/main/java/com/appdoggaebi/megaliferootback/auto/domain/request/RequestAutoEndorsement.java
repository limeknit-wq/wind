package com.appdoggaebi.megaliferootback.auto.domain.request;

import lombok.Data;

@Data
public class RequestAutoEndorsement {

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
}
