package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoDailyReport {

    private String reportDate;
    private Integer totalContracts;
    private Long totalPremium;
}
