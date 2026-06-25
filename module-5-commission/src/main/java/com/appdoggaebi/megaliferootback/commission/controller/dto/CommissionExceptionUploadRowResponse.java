package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestPayCommissionException2;

import java.sql.Timestamp;
import java.util.Map;
import java.util.Objects;

public record CommissionExceptionUploadRowResponse(
        String performanceMonth,
        Long serialNumber,
        String exceptionType,
        String registerEmployeeCode,
        String excelRegistrationYn,
        String branchManagerCode,
        String collectionEmployee,
        Long paymentAmount,
        Long deductionAmount,
        String taxBaseYn,
        String previousPaymentDeductionYn,
        String withholdingTaxDeductionYn,
        String paymentDeductionItem,
        String remarks,
        String directReflection,
        String contributionReflectionYn,
        String policyYn,
        String policyNumber,
        String insuranceCompanyCode,
        String insuranceCompanyName,
        String headquartersCode,
        String branchCode,
        String subBranchCode,
        String centerCode,
        String teamCode,
        String registerDate,
        String modifyDate
) {
    public static CommissionExceptionUploadRowResponse fromEntity(TestPayCommissionException2 entity) {
        Objects.requireNonNull(entity, "entity");
        return new CommissionExceptionUploadRowResponse(
                entity.getPerformanceMonth(),
                entity.getSerialNumber(),
                entity.getExceptionType(),
                entity.getRegisterEmployeeCode(),
                entity.getExcelRegistrationYn(),
                entity.getBranchManagerCode(),
                entity.getCollectionEmployee(),
                entity.getPaymentAmount(),
                entity.getDeductionAmount(),
                entity.getTaxBaseYn(),
                entity.getPreviousPaymentDeductionYn(),
                entity.getWithholdingTaxDeductionYn(),
                entity.getPaymentDeductionItem(),
                entity.getRemarks(),
                entity.getDirectReflection(),
                entity.getContributionReflectionYn(),
                entity.getPolicyYn(),
                entity.getPolicyNumber(),
                entity.getInsuranceCompanyCode(),
                entity.getInsuranceCompanyName(),
                entity.getHeadquartersCode(),
                entity.getBranchCode(),
                entity.getSubBranchCode(),
                entity.getCenterCode(),
                entity.getTeamCode(),
                dateTimeString(entity.getRegisterDate()),
                dateTimeString(entity.getModifyDate())
        );
    }

    public static CommissionExceptionUploadRowResponse fromSearchRow(Map<String, Object> row) {
        Objects.requireNonNull(row, "row");
        return new CommissionExceptionUploadRowResponse(
                stringValue(row.get("업적년월")),
                longValue(row.get("일련번호")),
                stringValue(row.get("예외처리구분")),
                stringValue(row.get("등록사원코드")),
                stringValue(row.get("엑셀등록여부")),
                stringValue(row.get("지사장코드")),
                stringValue(row.get("수금사원")),
                longValue(row.get("지급액")),
                longValue(row.get("공제액")),
                stringValue(row.get("과표여부")),
                stringValue(row.get("기지급공제여부")),
                stringValue(row.get("원천세공제여부")),
                stringValue(row.get("지급_공제항목")),
                stringValue(row.get("비고")),
                stringValue(row.get("해당사원직접반영")),
                stringValue(row.get("분담금반영여부")),
                stringValue(row.get("시책여부")),
                stringValue(row.get("증권번호")),
                stringValue(row.get("보험사코드")),
                stringValue(row.get("보험사명")),
                stringValue(row.get("본부코드")),
                stringValue(row.get("지사코드")),
                stringValue(row.get("지점코드")),
                stringValue(row.get("센터코드")),
                stringValue(row.get("팀코드")),
                dateTimeString(row.get("등록일자")),
                dateTimeString(row.get("수정일자"))
        );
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

    private static String dateTimeString(Object value) {
        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().toString();
        }
        return value == null ? null : value.toString();
    }
}
