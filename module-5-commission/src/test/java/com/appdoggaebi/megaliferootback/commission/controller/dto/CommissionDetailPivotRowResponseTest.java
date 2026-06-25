package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionDetailPivotRowResponseTest {

    @Test
    void mapsPivotSqlAliasesToTypedResponse() {
        CommissionDetailPivotRowResponse response = CommissionDetailPivotRowResponse.fromLegacyRow(sampleRow());

        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가생명");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.premium()).isEqualTo(100000L);
        assertThat(response.convertedPremium()).isEqualTo(80000L);
        assertThat(response.paymentInstallment()).isEqualTo(1);
        assertThat(response.paymentCommission()).isEqualTo(12345L);
        assertThat(response.businessUnitLeaderCode()).isNull();
        assertThat(response.branchLeaderCode()).isEqualTo("M-HQ");
        assertThat(response.branchLeaderCommission()).isEqualTo(3000L);
        assertThat(response.contractorName()).isEqualTo("계약자");
        assertThat(response.detailType()).isEqualTo("초회");
        assertThat(response.status()).isEqualTo("정상");
        assertThat(response.headquartersName()).isEqualTo("본부명");
    }

    @Test
    void serializesPivotFieldsWithoutLegacyAliases() {
        JsonNode json = DtoTestSupport.tree(CommissionDetailPivotRowResponse.fromLegacyRow(sampleRow()));

        assertThat(json.get("employeeCode").asText()).isEqualTo("M0001");
        assertThat(json.get("insuranceCompanyName").asText()).isEqualTo("메가생명");
        assertThat(json.get("paymentCommission").asLong()).isEqualTo(12345L);
        assertThat(json.get("branchLeaderCode").asText()).isEqualTo("M-HQ");
        assertThat(json.get("branchLeaderCommission").asLong()).isEqualTo(3000L);
        assertThat(json.get("detailType").asText()).isEqualTo("초회");
        assertThat(json.get("사원코드")).isNull();
    }

    @Test
    void failsWhenPivotAliasIsMissing() {
        Map<String, Object> row = sampleRow();
        row.remove("팀");

        assertThatThrownBy(() -> CommissionDetailPivotRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing required column alias: 팀");
    }

    private static Map<String, Object> sampleRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원코드", "M0001");
        row.put("사원명", "홍길동");
        row.put("보험사", "메가생명");
        row.put("증권번호", "POL123");
        row.put("계약일자", "20260115");
        row.put("상품명", "테스트상품");
        row.put("보험료", BigDecimal.valueOf(100000));
        row.put("환산보험료", 80000L);
        row.put("지급회차", 1);
        row.put("지급수수료", 12345L);
        row.put("사업단장코드", null);
        row.put("사업단장명", null);
        row.put("지사장코드", "M-HQ");
        row.put("지사장명", "지사장");
        row.put("지점장코드", "M-BR");
        row.put("지점장명", "지점장");
        row.put("팀장코드", "M-TM");
        row.put("팀장명", "팀장");
        row.put("사업단장수수료", null);
        row.put("지사장수수료", 3000L);
        row.put("지점장수수료", 2000L);
        row.put("팀장수수료", 1000L);
        row.put("계약자명", "계약자");
        row.put("상품종류", "보장성");
        row.put("구분", "초회");
        row.put("상태", "정상");
        row.put("비고", "검증");
        row.put("본부", "본부명");
        row.put("지점", "지점명");
        row.put("팀", "팀명");
        return row;
    }
}
