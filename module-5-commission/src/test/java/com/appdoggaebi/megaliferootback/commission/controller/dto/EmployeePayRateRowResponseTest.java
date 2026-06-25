package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class EmployeePayRateRowResponseTest {

    @Test
    void mapsLegacyKoreanAliasesToResponseFields() {
        EmployeePayRateRowResponse response = EmployeePayRateRowResponse.fromLegacyRow(legacyRow());

        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.positionCode()).isEqualTo("P01");
        assertThat(response.positionName()).isEqualTo("팀장");
        assertThat(response.resignedStatus()).isEqualTo("재직");
        assertThat(response.commissionGrade()).isEqualTo(1);
        assertThat(response.commissionGradeName()).isEqualTo("수수료A");
        assertThat(response.commissionPaymentRate()).isEqualTo(new BigDecimal("12.500"));
        assertThat(response.commissionPaymentBasis()).isEqualTo("보험료");
        assertThat(response.maintenanceGrade()).isEqualTo(2);
        assertThat(response.maintenanceGradeName()).isEqualTo("유지A");
        assertThat(response.maintenancePaymentRate()).isEqualTo(new BigDecimal("3.300"));
        assertThat(response.maintenancePaymentBasis()).isEqualTo("계약");
        assertThat(response.reserveGrade()).isEqualTo(7);
        assertThat(response.reserveGradeName()).isEqualTo("적립A");
        assertThat(response.reserveRate()).isEqualTo(new BigDecimal("1.200"));
        assertThat(response.reserveBasis()).isEqualTo("월");
    }

    @Test
    void keepsLegacyKoreanJsonKeysAndNumericRates() {
        EmployeePayRateRowResponse response = EmployeePayRateRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("사원명").asText()).isEqualTo("홍길동");
        assertThat(json.get("수수료지급율").isNumber()).isTrue();
        assertThat(json.get("적립율").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("수수료지급율");

        assertThatThrownBy(() -> EmployeePayRateRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing employee pay-rate row field: 수수료지급율");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원명", "홍길동");
        row.put("사원코드", "E001");
        row.put("직책코드", "P01");
        row.put("직책명", "팀장");
        row.put("재직구분", "재직");
        row.put("수수료등급", 1);
        row.put("수수료등급명", "수수료A");
        row.put("수수료지급율", new BigDecimal("12.500"));
        row.put("수수료지급기준", "보험료");
        row.put("유지등급", 2);
        row.put("유지등급명", "유지A");
        row.put("유지지급율", new BigDecimal("3.300"));
        row.put("유지지급기준", "계약");
        row.put("손보등급", 3);
        row.put("손보등급명", "손보A");
        row.put("손보지급율", new BigDecimal("4.400"));
        row.put("손보지급기준", "보험료");
        row.put("손보유지등급", 4);
        row.put("손보유지등급명", "손보유지A");
        row.put("손보유지지급율", new BigDecimal("5.500"));
        row.put("손보유지지급기준", "계약");
        row.put("자동차등급", 5);
        row.put("자동차등급명", "자동차A");
        row.put("자동차지급율", new BigDecimal("6.600"));
        row.put("자동차지급기준", "보험료");
        row.put("일반등급", 6);
        row.put("일반등급명", "일반A");
        row.put("일반지급율", new BigDecimal("7.700"));
        row.put("일반지급기준", "보험료");
        row.put("적립등급", 7);
        row.put("적립등급명", "적립A");
        row.put("적립율", new BigDecimal("1.200"));
        row.put("적립기준", "월");
        return row;
    }
}
