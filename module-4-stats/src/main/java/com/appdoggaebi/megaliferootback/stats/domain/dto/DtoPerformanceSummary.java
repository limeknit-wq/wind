package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoPerformanceSummary {

    private Integer totalContractCount;
    private Long totalPremium;
    private Long monthlyAvgPremium;
}
