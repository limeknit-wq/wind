package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoInsuranceStatus {

    private String insuranceCompanyCode;
    private String insuranceCompanyName;
    private Integer contractCount;
    private Long totalPremium;
}
