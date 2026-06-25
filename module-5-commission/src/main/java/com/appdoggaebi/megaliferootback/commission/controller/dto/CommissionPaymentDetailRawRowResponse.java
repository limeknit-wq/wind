package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;

import java.math.BigDecimal;
import java.util.Objects;

public record CommissionPaymentDetailRawRowResponse(
        String performanceMonth,
        String paymentMonth,
        String employeeCode,
        String employeeName,
        String headquartersCode,
        String headquartersName,
        String branchCode,
        String branchName,
        String subBranchCode,
        String subBranchName,
        String centerCode,
        String centerName,
        String teamCode,
        String teamName,
        String partnerCompany,
        String commissionName,
        String policyNumber,
        String productName,
        Integer installment,
        String collectionEmployeeCode,
        String collectionEmployeeName,
        String commissionType,
        String paymentType,
        Long paidPremium,
        Long convertedPremium,
        BigDecimal paymentRate,
        Long paymentAmount,
        String contractDate,
        String contractStatus,
        String productCategory,
        String paymentMethod,
        String contractor
) {
    public static CommissionPaymentDetailRawRowResponse fromEntity(
            CommissionDetailEmployee entity,
            String paymentMonth,
            String employeeName,
            String headquartersName,
            String branchName,
            String subBranchName,
            String centerName,
            String teamName,
            String partnerCompany,
            String collectionEmployeeName,
            String commissionName
    ) {
        Objects.requireNonNull(entity, "entity");
        return new CommissionPaymentDetailRawRowResponse(
                entity.getPerformanceMonth(),
                paymentMonth,
                entity.getEmployeeCode(),
                employeeName,
                entity.getHeadquartersCode(),
                headquartersName,
                entity.getBranchCode(),
                branchName,
                entity.getSubBranchCode(),
                subBranchName,
                entity.getCenterCode(),
                centerName,
                entity.getTeamCode(),
                teamName,
                partnerCompany,
                commissionName,
                entity.getPolicyNumber(),
                entity.getProductName(),
                entity.getInstallment(),
                entity.getCollectionEmployeeCode(),
                collectionEmployeeName,
                entity.getCommissionType(),
                entity.getPaymentType(),
                entity.getPaidPremium(),
                entity.getConvertedPremium(),
                entity.getPaymentRate(),
                entity.getPaymentAmount(),
                entity.getContractDate(),
                entity.getContractStatus(),
                entity.getProductCategory(),
                entity.getPaymentMethod(),
                entity.getContractor()
        );
    }
}
