package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record CommissionIncomeConversionRuleResponse(
        String headquartersCode,
        String branchCode,
        String subBranchCode,
        String insuranceCompanyCode,
        String insuranceCompanyType,
        String productType,
        Integer paymentStart,
        Integer paymentEnd,
        String paymentCycle,
        String productCode,
        String productName,
        String paymentBasis,
        String startDate,
        String endDate,
        Integer seq,
        BigDecimal adjustmentRate,
        String endType,
        String registrar,
        String systemDate
) {
    public static CommissionIncomeConversionRuleResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionIncomeConversionRuleResponse(
                CommissionRuleLegacyRow.string(row, "본부"),
                CommissionRuleLegacyRow.string(row, "지사"),
                CommissionRuleLegacyRow.string(row, "지점"),
                CommissionRuleLegacyRow.string(row, "보험사코드"),
                CommissionRuleLegacyRow.string(row, "보험사구분"),
                CommissionRuleLegacyRow.string(row, "상품구분"),
                CommissionRuleLegacyRow.integer(row, "납입시작"),
                CommissionRuleLegacyRow.integer(row, "납입종료"),
                CommissionRuleLegacyRow.string(row, "납입주기"),
                CommissionRuleLegacyRow.string(row, "상품코드"),
                CommissionRuleLegacyRow.string(row, "상품명"),
                CommissionRuleLegacyRow.string(row, "지급기준"),
                CommissionRuleLegacyRow.string(row, "시작일자"),
                CommissionRuleLegacyRow.string(row, "종료일자"),
                CommissionRuleLegacyRow.integer(row, "SEQ"),
                CommissionRuleLegacyRow.decimal(row, "조정율"),
                CommissionRuleLegacyRow.string(row, "종료구분"),
                CommissionRuleLegacyRow.string(row, "등록자"),
                CommissionRuleLegacyRow.dateTimeString(row, "시스템일자")
        );
    }
}
