package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.Fav5OvPAYRATE;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Objects;

public record CommissionOvOrgRowResponse(
        Long serialNumber,
        String storeCode,
        String colUnnamed,
        String colUnnamed2,
        String category,
        String grade,
        Long colUnnamed3,
        Long colUnnamed4,
        BigDecimal paymentRate,
        Long amount,
        String registrar,
        String registerDate,
        String modifier,
        String modifyDate
) {
    public static CommissionOvOrgRowResponse fromEntity(Fav5OvPAYRATE entity) {
        Objects.requireNonNull(entity, "entity");
        return new CommissionOvOrgRowResponse(
                entity.getSerialNumber(),
                entity.getStoreCode(),
                entity.getColUnnamed(),
                entity.getColUnnamed2(),
                entity.getCategory(),
                entity.getGrade(),
                entity.getColUnnamed3(),
                entity.getColUnnamed4(),
                entity.getPaymentRate(),
                entity.getAmount(),
                entity.getRegistrar(),
                formatDate(entity.getRegisterDate()),
                entity.getModifier(),
                formatDate(entity.getModifyDate())
        );
    }

    private static String formatDate(LocalDateTime value) {
        return value != null ? value.toString() : null;
    }
}
