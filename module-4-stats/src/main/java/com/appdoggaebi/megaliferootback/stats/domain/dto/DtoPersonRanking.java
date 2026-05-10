package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoPersonRanking {

    private Integer rank;
    private String employeeName;
    private String employeeCode;
    private Integer contractCount;
    private Long monthlyPremium;
    private Long firstPremium;
    private Double shareRate;
}
