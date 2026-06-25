package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionCalcCompareEmployeeDetailResponseTest {

    @Test
    void mapsEmployeeDetailCompareSqlAliasesToTypedResponse() {
        CommissionCalcCompareEmployeeDetailResponse response =
                CommissionCalcCompareEmployeeDetailResponse.fromLegacyRow(sampleRow());

        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.collectionEmployeeCode()).isEqualTo("M0002");
        assertThat(response.collectionEmployeeName()).isEqualTo("수금자");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.installment()).isEqualTo(3);
        assertThat(response.commissionType()).isEqualTo("관리자");
        assertThat(response.commissionTypeName()).isEqualTo("팀장수수료");
        assertThat(response.commissionAggregationType()).isEqualTo("정산");
        assertThat(response.newPaymentAmount()).isEqualTo(12000L);
        assertThat(response.legacyPaymentAmount()).isEqualTo(10000L);
        assertThat(response.paymentAmountDiff()).isEqualTo(2000L);
        assertThat(response.newPaymentRate()).isEqualTo(new BigDecimal("12.345"));
        assertThat(response.legacyPaymentRate()).isEqualTo(new BigDecimal("10.000"));
        assertThat(response.contractDate()).isEqualTo("20260115");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR1001");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가생명");
        assertThat(response.flatRateRuleSeq()).isEqualTo(17);
        assertThat(response.existenceType()).isEqualTo("양쪽");
    }

    @Test
    void serializesCompareEmployeeDetailFields() {
        JsonNode json = DtoTestSupport.tree(CommissionCalcCompareEmployeeDetailResponse.fromLegacyRow(sampleRow()));

        assertThat(json.get("employeeCode").asText()).isEqualTo("M0001");
        assertThat(json.get("employeeName").asText()).isEqualTo("홍길동");
        assertThat(json.get("newPaymentAmount").asLong()).isEqualTo(12000L);
        assertThat(json.get("legacyPaymentAmount").asLong()).isEqualTo(10000L);
        assertThat(json.get("newPaymentRate").decimalValue().toPlainString()).isEqualTo("12.345");
        assertThat(json.get("existenceType").asText()).isEqualTo("양쪽");
        assertThat(json.get("사원코드")).isNull();
    }

    @Test
    void failsWhenRequiredSqlAliasIsMissing() {
        Map<String, Object> row = sampleRow();
        row.remove("보험사코드");

        assertThatThrownBy(() -> CommissionCalcCompareEmployeeDetailResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing required column alias: 보험사코드");
    }

    private static Map<String, Object> sampleRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원코드", "M0001");
        row.put("수금사원코드", "M0002");
        row.put("증권번호", "POL123");
        row.put("회차", 3);
        row.put("수수료구분", "관리자");
        row.put("수수료구분명", "팀장수수료");
        row.put("수수료집계구분", "정산");
        row.put("신규지급액", BigDecimal.valueOf(12000));
        row.put("기존지급액", 10000L);
        row.put("지급액차이", 2000L);
        row.put("신규지급율", new BigDecimal("12.345"));
        row.put("기존지급율", new BigDecimal("10.000"));
        row.put("계약일자", "20260115");
        row.put("보험사코드", "ISR1001");
        row.put("정률규정SEQ", 17);
        row.put("존재구분", "양쪽");
        row.put("사원명", "홍길동");
        row.put("수금사원명", "수금자");
        row.put("보험사명", "메가생명");
        return row;
    }
}
