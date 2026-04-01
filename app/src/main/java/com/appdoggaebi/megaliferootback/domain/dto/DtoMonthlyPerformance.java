package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoMonthlyPerformance {

    private String performanceMonth;
    private Integer contractCount;
    private Long totalPremium;
    private Long conversionPremium;
}
