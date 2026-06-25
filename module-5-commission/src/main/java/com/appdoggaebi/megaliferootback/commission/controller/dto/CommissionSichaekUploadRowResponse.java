package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUploadSichaek;

import java.util.Objects;

public record CommissionSichaekUploadRowResponse(
        String closing,
        Integer seq,
        String collectionEmployeeCode,
        String insuranceCompanyCode,
        String policyNumber,
        String contractDate,
        String productName,
        Integer premium,
        Integer convertedPremium,
        Integer paymentInstallment,
        Long paidCommission,
        String businessUnitCodeCode,
        String branchManagerCode,
        String subBranchCodeCode,
        String teamCode,
        Long businessUnitCodeCommission,
        Long branchManagerCommission,
        Long subBranchCodeCommission,
        Long teamCommission,
        String contractorName,
        String productCategory,
        String contractStatus,
        String category,
        String remarks,
        String registrar,
        String systemDate
) {
    public static CommissionSichaekUploadRowResponse fromEntity(
            TestCommissionGMaintenancePaymentOUploadSichaek entity
    ) {
        Objects.requireNonNull(entity, "entity");
        return new CommissionSichaekUploadRowResponse(
                entity.getClosing(),
                entity.getSeq(),
                entity.getCollectionEmployeeCode(),
                entity.getInsuranceCompanyCode(),
                entity.getPolicyNumber(),
                entity.getContractDate(),
                entity.getProductName(),
                entity.getPremium(),
                entity.getConvertedPremium(),
                entity.getPaymentInstallment(),
                entity.getPaidCommission(),
                entity.getBusinessUnitCodeCode(),
                entity.getBranchManagerCode(),
                entity.getSubBranchCodeCode(),
                entity.getTeamCode(),
                entity.getBusinessUnitCodeCommission(),
                entity.getBranchManagerCommission(),
                entity.getSubBranchCodeCommission(),
                entity.getTeamCommission(),
                entity.getContractorName(),
                entity.getProductCategory(),
                entity.getContractStatus(),
                entity.getCategory(),
                entity.getRemarks(),
                entity.getRegistrar(),
                entity.getSystemDate() == null ? null : entity.getSystemDate().toString()
        );
    }
}
