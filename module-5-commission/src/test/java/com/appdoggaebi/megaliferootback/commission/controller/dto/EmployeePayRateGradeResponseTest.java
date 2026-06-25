package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class EmployeePayRateGradeResponseTest {

    @Test
    void mapsLegacyKoreanAliasesToResponseFields() {
        EmployeePayRateGradeResponse response = EmployeePayRateGradeResponse.fromLegacyRow(legacyRow());

        assertThat(response.grade()).isEqualTo(1);
        assertThat(response.gradeName()).isEqualTo("A등급");
        assertThat(response.gradeType()).isEqualTo("수수료");
        assertThat(response.paymentBasis()).isEqualTo("보험료");
        assertThat(response.paymentRate()).isEqualTo(new BigDecimal("12.500"));
    }

    @Test
    void keepsLegacyKoreanJsonKeysAndNumericRate() {
        EmployeePayRateGradeResponse response = EmployeePayRateGradeResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("등급").asInt()).isEqualTo(1);
        assertThat(json.get("등급명").asText()).isEqualTo("A등급");
        assertThat(json.get("지급율").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("지급율");

        assertThatThrownBy(() -> EmployeePayRateGradeResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing employee pay-rate grade field: 지급율");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("등급", 1);
        row.put("등급명", "A등급");
        row.put("등급구분", "수수료");
        row.put("지급기준", "보험료");
        row.put("지급율", new BigDecimal("12.500"));
        return row;
    }
}
