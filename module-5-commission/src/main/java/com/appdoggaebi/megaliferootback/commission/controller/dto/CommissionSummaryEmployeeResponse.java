package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.math.BigDecimal;
import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionSummaryEmployeeResponse(
        String performanceMonth,
        String employeeCode,
        String employeeName,
        String employmentStatus,
        String headquartersCode,
        String branchCode,
        String subBranchCode,
        String centerCode,
        String teamCode,
        String paymentType,
        Integer newContractCount,
        Long newContractPremium,
        Integer maintenanceContractCount,
        Long maintenanceContractPremium,
        Integer cancellationCount,
        Long paidCommission,
        Long refundCommission,
        Long otherPaymentDeductionPreTaxCount,
        Long otherPaymentPreTax,
        Long otherDeductionPreTax,
        Long otherPaymentPreTaxGoods,
        Long preTaxPayment,
        Long incomeTax,
        Long residentTax,
        Long vatTax,
        Long afterTaxPayment,
        Long otherPaymentDeductionAfterTaxCount,
        Long otherPaymentAfterTax,
        Long otherDeductionAfterTax,
        Long holdPayment,
        Long heldPayment,
        Long actualPayment,
        Long previousMonthUnrecoveredBalance,
        Long currentMonthRefundAmount,
        Long currentMonthUnrecoveredBalance,
        String registrar,
        String remarks,
        String systemDate
) {
    public static CommissionSummaryEmployeeResponse fromSummaryTestRow(Map<String, Object> row, String employmentStatus) {
        return new CommissionSummaryEmployeeResponse(
                stringValue(row.get("업적년월")),
                stringValue(row.get("사원코드")),
                stringValue(row.get("사원명")),
                employmentStatus,
                stringValue(row.get("본부코드")),
                stringValue(row.get("지사코드")),
                stringValue(row.get("지점코드")),
                stringValue(row.get("센터코드")),
                stringValue(row.get("팀코드")),
                stringValue(row.get("지급구분")),
                intValue(row.get("신계약건수")),
                longValue(row.get("신계약보험료")),
                intValue(row.get("유지계약건수")),
                longValue(row.get("유지계약보험료")),
                intValue(row.get("해약건수")),
                longValue(row.get("지급수수료")),
                longValue(row.get("환수수수료")),
                longValue(row.get("기타지급공제세전건수")),
                longValue(row.get("기타지급세전")),
                longValue(row.get("기타공제세전")),
                longValue(row.get("기타지급세전물품")),
                longValue(row.get("세전지급액")),
                longValue(row.get("소득세")),
                longValue(row.get("주민세")),
                longValue(row.get("부가세")),
                longValue(row.get("세후지급액")),
                longValue(row.get("기타지급공제세후건수")),
                longValue(row.get("기타지급세후")),
                longValue(row.get("기타공제세후")),
                longValue(row.get("지급보류액")),
                longValue(row.get("보류지급액")),
                longValue(row.get("실지급액")),
                longValue(row.get("전월미환수잔액")),
                longValue(row.get("당월환수금액")),
                longValue(row.get("당월미환수잔액")),
                stringValue(row.get("등록자")),
                stringValue(row.get("비고")),
                stringValue(row.get("시스템일자"))
        );
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static Integer intValue(Object value) {
        if (value instanceof Number number) {
            return number.intValue();
        }
        if (value == null) {
            return null;
        }
        return Integer.valueOf(value.toString());
    }

    private static Long longValue(Object value) {
        if (value instanceof BigDecimal decimal) {
            return decimal.longValue();
        }
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null) {
            return null;
        }
        return Long.valueOf(value.toString());
    }
}
