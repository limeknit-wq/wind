package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionMcbRegisterRowResponseTest {

    @Test
    void mapsLegacyRepositoryAliasesToResponse() {
        CommissionMcbRegisterRowResponse response = CommissionMcbRegisterRowResponse.fromLegacyRow(legacyRow());

        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.inputDate()).isEqualTo("20240101");
        assertThat(response.headquartersCode()).isEqualTo("H001");
        assertThat(response.headquartersName()).isEqualTo("서울본부");
        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.positionName()).isEqualTo("팀장");
        assertThat(response.resignedStatus()).isEqualTo("재직");
        assertThat(response.insuranceCompanyType()).isEqualTo("생보");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가보험");
        assertThat(response.productInsuranceType()).isEqualTo("장기");
        assertThat(response.totalPaymentInstallment()).isEqualTo(60);
        assertThat(response.totalPaymentRate()).isEqualTo(new BigDecimal("120.000"));
        assertThat(response.payRate01()).isEqualTo(new BigDecimal("1.100"));
        assertThat(response.payRate60()).isEqualTo(new BigDecimal("60.6000"));
        assertThat(response.endType()).isEqualTo("N");
        assertThat(response.category()).isEqualTo("현재");
    }

    @Test
    void serializesPayRatesAsJsonNumbers() {
        CommissionMcbRegisterRowResponse response = CommissionMcbRegisterRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("totalPaymentRate").isNumber()).isTrue();
        assertThat(json.get("payRate01").isNumber()).isTrue();
        assertThat(json.get("payRate60").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("payRate60");

        assertThatThrownBy(() -> CommissionMcbRegisterRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing MCB register field: payRate60");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("seq", 10);
        row.put("inputDate", "20240101");
        row.put("headquartersCode", "H001");
        row.put("headquartersName", "서울본부");
        row.put("branchCode", "B001");
        row.put("branchName", "강남지사");
        row.put("subBranchCode", "S001");
        row.put("subBranchName", "서초지점");
        row.put("centerCode", "C001");
        row.put("centerName", "센터");
        row.put("teamCode", "T001");
        row.put("teamName", "팀");
        row.put("employeeCode", "E001");
        row.put("employeeName", "홍길동");
        row.put("positionName", "팀장");
        row.put("resignedStatus", "재직");
        row.put("insuranceCompanyType", "생보");
        row.put("insuranceCompanyCode", "ISR101");
        row.put("insuranceCompanyName", "메가보험");
        row.put("productInsuranceType", "장기");
        row.put("paymentStart", 1);
        row.put("paymentEnd", 60);
        row.put("paymentCycle", "월납");
        row.put("productCode", "P001");
        row.put("productName", "상품A");
        row.put("paymentBasis", "보험료");
        row.put("paymentDateValue", "월말");
        row.put("commissionPositionGrade", "FC");
        row.put("startDate", "20240101");
        row.put("endDate", "99991231");
        row.put("totalPaymentInstallment", 60);
        row.put("totalPaymentRate", new BigDecimal("120.000"));
        row.put("advancePaymentMonth", 1);
        row.put("overdue", new BigDecimal("0.100"));
        row.put("collectionTransfer", new BigDecimal("0.200"));
        row.put("insuranceGuarantee", "Y");
        row.put("firstPaymentBasis", "초회");
        row.put("accumulationRate", new BigDecimal("1.500"));
        for (int i = 1; i <= 60; i++) {
            row.put(String.format("payRate%02d", i), new BigDecimal(i + "." + i + "00"));
        }
        row.put("endType", "N");
        row.put("category", "현재");
        return row;
    }
}
