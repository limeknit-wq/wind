package com.appdoggaebi.megaliferootback.commission.controller.dto;

import java.math.BigDecimal;
import java.util.Map;

public record CommissionDetailEmployeeResponse(
        String performanceMonth,
        String employeeCode,
        String headquartersCode,
        String branchCode,
        String subBranchCode,
        String centerCode,
        String teamCode,
        String commissionName,
        String partnerCompany,
        String policyNumber,
        Integer installment,
        String commissionType,
        String paymentType,
        String commissionAggregationType,
        String collectionEmployeeCode,
        String productCategory,
        String paymentMethod,
        String productName,
        Long paidPremium,
        Long convertedPremium,
        BigDecimal paymentRate,
        Long paymentAmount,
        String previousPaymentDate,
        String closingType,
        String commissionTypeName,
        String contractor,
        String contractDate,
        String productInsuranceType,
        Long settlementMonthPremium,
        String accumulationType,
        String registrar,
        String remarks,
        String systemDate,
        String contractStatus,
        BigDecimal basePaymentRate,
        String excelRemarks
) {
    public static CommissionDetailEmployeeResponse fromDetailTestRow(Map<String, Object> row) {
        return new CommissionDetailEmployeeResponse(
                stringValue(required(row, "업적년월")),
                stringValue(required(row, "사원코드")),
                stringValue(required(row, "본부코드")),
                stringValue(required(row, "지사코드")),
                stringValue(required(row, "지점코드")),
                stringValue(required(row, "센터코드")),
                stringValue(required(row, "팀코드")),
                stringValue(required(row, "수수료명")),
                stringValue(required(row, "제휴사")),
                stringValue(required(row, "증권번호")),
                intValue(required(row, "회차")),
                stringValue(required(row, "수수료구분")),
                stringValue(required(row, "지급구분")),
                stringValue(required(row, "수수료집계구분")),
                stringValue(required(row, "수금사원코드")),
                stringValue(required(row, "상품종류")),
                stringValue(required(row, "납입방법")),
                stringValue(required(row, "상품명")),
                longValue(required(row, "납입보험료")),
                longValue(required(row, "환산보험료")),
                decimalValue(required(row, "지급율")),
                longValue(required(row, "지급액")),
                stringValue(required(row, "기지급일")),
                stringValue(required(row, "마감구분")),
                stringValue(required(row, "수수료구분명")),
                stringValue(required(row, "계약자")),
                stringValue(required(row, "계약일자")),
                stringValue(required(row, "상품보종")),
                longValue(required(row, "정산월초")),
                stringValue(required(row, "적립구분")),
                stringValue(required(row, "등록자")),
                stringValue(required(row, "비고")),
                stringValue(required(row, "시스템일자")),
                stringValue(required(row, "계약상태")),
                decimalValue(required(row, "기본지급율")),
                stringValue(required(row, "엑셀비고"))
        );
    }

    private static Object required(Map<String, Object> row, String alias) {
        if (!row.containsKey(alias)) {
            throw new IllegalArgumentException("Missing required column alias: " + alias);
        }
        return row.get(alias);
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
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null) {
            return null;
        }
        return Long.valueOf(value.toString());
    }

    private static BigDecimal decimalValue(Object value) {
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return BigDecimal.valueOf(number.doubleValue());
        }
        if (value == null) {
            return null;
        }
        return new BigDecimal(value.toString());
    }
}
