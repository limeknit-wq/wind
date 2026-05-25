package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 엑셀 일괄 업로드 결과 리포트.
 *
 * 정책: 실패 행 skip + 결과 리포트 (B2).
 * - successCount: 성공 등록 건수
 * - failedCount: 실패 건수
 * - errors: 실패 행별 사유 (rowNumber 는 엑셀상 1-based, 헤더가 1행이므로 데이터 첫 행은 2)
 */
public record FcCustomerExcelUploadResult(
        int successCount,
        int failedCount,
        List<RowError> errors
) {
    public record RowError(int rowNumber, String reason) {}
}
