package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionContractUpload;
import com.fasterxml.jackson.annotation.JsonInclude;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.Map;
import java.util.Objects;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record CommissionContractUploadRowResponse(
        String applyMonth,
        String headquartersCode,
        String employeeCode,
        String employeeName,
        String commissionPosition,
        String contractDate,
        String insuranceCompanyCode,
        String insuranceCompanyName,
        String policyNumber,
        String productType,
        Long premium,
        Long convertedPremium,
        Long convertedPremium2,
        Long convertedPremium3,
        Long efficiency,
        String productName,
        String paymentMethod,
        String paymentDuration,
        String contractStatus,
        String statusChangeDate,
        Integer lastInstallment,
        String paymentType,
        Integer installment2,
        String contractor,
        Long refundCommission,
        BigDecimal refundRate,
        String registrar,
        String systemDate
) {
    public static CommissionContractUploadRowResponse fromEntity(
            CommissionContractUpload entity,
            String employeeName,
            String insuranceCompanyName
    ) {
        Objects.requireNonNull(entity, "entity");
        return new CommissionContractUploadRowResponse(
                entity.getColUnnamed(),
                entity.getHeadquartersCode(),
                entity.getCollectionEmployee(),
                emptyIfNull(employeeName),
                entity.getCommissionPositionGrade(),
                entity.getContractDate(),
                entity.getInsuranceCompany(),
                emptyIfNull(insuranceCompanyName),
                entity.getPolicyNumber(),
                entity.getProductCategory(),
                entity.getPremium(),
                entity.getConvertedPremium(),
                entity.getConversion2(),
                entity.getConversion3(),
                entity.getRate(),
                entity.getProductName(),
                entity.getPaymentMethod(),
                entity.getColUnnamed2(),
                entity.getContractStatus(),
                entity.getStatusChangeDate(),
                entity.getInstallment(),
                entity.getPayment(),
                entity.getInstallment2(),
                entity.getContractor(),
                entity.getRefundCommission(),
                null,
                entity.getRegistrar(),
                dateTimeString(entity.getSystemDate())
        );
    }

    public static CommissionContractUploadRowResponse fromIncomeSearchRow(Map<String, Object> row) {
        Objects.requireNonNull(row, "row");
        return new CommissionContractUploadRowResponse(
                stringValue(row.get("적용월")),
                null,
                stringValue(row.get("수금사원")),
                stringValue(row.get("사원명")),
                stringValue(row.get("수수료직급")),
                stringValue(row.get("계약일자")),
                stringValue(row.get("보험사코드")),
                stringValue(row.get("보험사명")),
                stringValue(row.get("증권번호")),
                stringValue(row.get("상품종류")),
                longValue(row.get("보험료")),
                longValue(row.get("환산보험료")),
                longValue(row.get("환산2차")),
                longValue(row.get("환산3차")),
                longValue(row.get("효율성적")),
                stringValue(row.get("상품명")),
                stringValue(row.get("납입방법")),
                stringValue(row.get("납입기간")),
                stringValue(row.get("계약상태")),
                stringValue(row.get("상태변경일자")),
                integerValue(row.get("종납회차")),
                stringValue(row.get("지급구분")),
                integerValue(row.get("분급회차")),
                null,
                longValue(row.get("수입수수료")),
                decimalValue(row.get("환수율")),
                stringValue(row.get("등록자")),
                dateTimeString(row.get("시스템일자"))
        );
    }

    private static String emptyIfNull(String value) {
        return value != null ? value : "";
    }

    private static String stringValue(Object value) {
        return value == null ? null : value.toString();
    }

    private static Long longValue(Object value) {
        if (value instanceof Number number) {
            return number.longValue();
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return Long.valueOf(value.toString());
    }

    private static Integer integerValue(Object value) {
        if (value instanceof Number number) {
            return number.intValue();
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return Integer.valueOf(value.toString());
    }

    private static BigDecimal decimalValue(Object value) {
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        if (value instanceof Number number) {
            return BigDecimal.valueOf(number.doubleValue());
        }
        if (value == null || value.toString().isBlank()) {
            return null;
        }
        return new BigDecimal(value.toString());
    }

    private static String dateTimeString(Object value) {
        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().toString();
        }
        return value == null ? null : value.toString();
    }
}
