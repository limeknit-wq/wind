package com.appdoggaebi.megaliferootback.stats.controller.dto;

import java.math.BigDecimal;

public record StatsMetricCellResponse(
        String key,
        String label,
        BigDecimal value,
        String unit,
        int order
) {
}
