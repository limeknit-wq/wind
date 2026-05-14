package com.appdoggaebi.megaliferootback.fc.point.dto;

public record FcPointLedgerItem(
        Long id,
        String type,         // CHARGE/USE/REFUND/EXPIRE/ADJUST
        long amount,
        long balanceAfter,
        Long paymentId,
        String memo,
        String registeredAt
) {}
