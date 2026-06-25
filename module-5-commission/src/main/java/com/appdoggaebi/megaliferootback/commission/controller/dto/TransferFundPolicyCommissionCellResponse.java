package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;

public record TransferFundPolicyCommissionCellResponse(
        String commissionName,
        BigDecimal amount
) {
}
