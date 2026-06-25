package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;

import java.util.Objects;

public record TransferFundExceptionDetailRowResponse(
        String employeeName,
        String paymentDeductionItem,
        Long paymentAmount,
        Long deductionAmount,
        String remarks,
        String policyNumber,
        String insuranceCompanyName,
        String branchName,
        String subBranchName,
        String taxBaseYn,
        String previousPaymentDeductionYn,
        String withholdingTaxDeductionYn,
        String contributionReflectionYn,
        String collectionEmployee
) {
    public static TransferFundExceptionDetailRowResponse fromEntity(
            PayCommissionException2 entity,
            String employeeName,
            String branchName,
            String subBranchName
    ) {
        Objects.requireNonNull(entity, "entity");
        return new TransferFundExceptionDetailRowResponse(
                valueOrFallback(employeeName, entity.getCollectionEmployee()),
                entity.getPaymentDeductionItem(),
                entity.getPaymentAmount(),
                entity.getDeductionAmount(),
                entity.getRemarks(),
                entity.getPolicyNumber(),
                entity.getInsuranceCompanyName(),
                emptyIfNull(branchName),
                emptyIfNull(subBranchName),
                entity.getTaxBaseYn(),
                entity.getPreviousPaymentDeductionYn(),
                entity.getWithholdingTaxDeductionYn(),
                entity.getContributionReflectionYn(),
                entity.getCollectionEmployee()
        );
    }

    private static String valueOrFallback(String value, String fallback) {
        return value != null ? value : fallback;
    }

    private static String emptyIfNull(String value) {
        return value != null ? value : "";
    }
}
