package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.util.Map;

public record CommissionIncomePerformanceRuleResponse(
        Integer seq,
        String headquartersCode,
        String branchCode,
        String subBranchCode,
        String insuranceCompanyType,
        String productType,
        String commissionName,
        String startDate,
        String endDate,
        Integer startRange,
        Integer endRange,
        String paymentType,
        String rateType,
        Integer commissionRate,
        String remarks,
        String endType,
        String registrar,
        String systemDate
) {
    public static CommissionIncomePerformanceRuleResponse fromLegacyRow(Map<String, Object> row) {
        return new CommissionIncomePerformanceRuleResponse(
                CommissionRuleLegacyRow.integer(row, "SEQ"),
                CommissionRuleLegacyRow.string(row, "본부"),
                CommissionRuleLegacyRow.string(row, "지사"),
                CommissionRuleLegacyRow.string(row, "지점"),
                CommissionRuleLegacyRow.string(row, "보험사구분"),
                CommissionRuleLegacyRow.string(row, "상품구분"),
                CommissionRuleLegacyRow.string(row, "수수료명"),
                CommissionRuleLegacyRow.string(row, "시작일자"),
                CommissionRuleLegacyRow.string(row, "종료일자"),
                CommissionRuleLegacyRow.integer(row, "시작구간"),
                CommissionRuleLegacyRow.integer(row, "종료구간"),
                CommissionRuleLegacyRow.string(row, "지급구분"),
                CommissionRuleLegacyRow.string(row, "율구분"),
                CommissionRuleLegacyRow.integer(row, "수수료율"),
                CommissionRuleLegacyRow.string(row, "비고"),
                CommissionRuleLegacyRow.string(row, "종료구분"),
                CommissionRuleLegacyRow.string(row, "등록자"),
                CommissionRuleLegacyRow.dateTimeString(row, "시스템일자")
        );
    }
}
