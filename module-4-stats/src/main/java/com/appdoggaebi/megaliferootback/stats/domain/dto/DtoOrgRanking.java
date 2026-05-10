package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoOrgRanking {

    private Integer rank;
    private String orgName;
    private Integer contractCount;
    private Long monthlyPremium;
    private Long firstPremium;
    private Double shareRate;
}
