package com.appdoggaebi.megaliferootback.stats.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class StatsPerformanceSummaryRowMapperTest {

    @Test
    @DisplayName("고정 지표는 record 필드로, 동적 보험사 breakdown은 metricCells로 이동한다")
    void fromLegacyRow_movesDynamicBreakdownToMetricCells() {
        Map<String, Object> legacyRow = legacyRow();
        legacyRow.put("교보생명_종신보험료", 90000L);
        legacyRow.put("삼성생명_보장성보험료", "120000");
        legacyRow.put("메트라이프_빈값", null);

        StatsPerformanceSummaryRowResponse response = StatsPerformanceSummaryRowMapper.fromLegacyRow(legacyRow);

        assertThat(response.buName()).isEqualTo("강남사업단");
        assertThat(response.hqName()).isEqualTo("강남본부");
        assertThat(response.brName()).isEqualTo("서울지점");
        assertThat(response.ctName()).isEqualTo("센터A");
        assertThat(response.tmName()).isEqualTo("팀A");
        assertThat(response.storeName()).isEqualTo("홍길동");
        assertThat(response.employeeCode()).isEqualTo("E0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.headCountTotal()).isEqualTo(1);
        assertThat(response.headCountActive()).isEqualTo(1);
        assertThat(response.activeRate()).isEqualTo("100.0");
        assertThat(response.lifeCount()).isEqualTo(1L);
        assertThat(response.lifeFirstPremium()).isEqualTo(120000L);

        JsonNode json = StatsDtoTestSupport.tree(response);
        assertThat(json.has("교보생명_종신보험료")).isFalse();
        assertThat(json.get("metricCells").get(0).get("key").asText()).isEqualTo("교보생명_종신보험료");
        assertThat(json.get("metricCells").get(1).get("key").asText()).isEqualTo("삼성생명_보장성보험료");
        assertThat(json.get("metricCells")).hasSize(2);
        assertThat(response.metricCells().get(0).value()).isEqualTo(new BigDecimal("90000"));
        assertThat(response.metricCells().get(1).value()).isEqualTo(new BigDecimal("120000"));
        assertThat(response.metricCells().get(0).unit()).isEqualTo("amount");
        assertThat(response.metricCells().get(0).order()).isEqualTo(0);
        assertThat(response.metricCells().get(1).order()).isEqualTo(1);
    }

    @Test
    @DisplayName("명세상 고정 지표가 빠지면 DTO 변환이 실패한다")
    void fromLegacyRow_rejectsMissingFixedField() {
        Map<String, Object> legacyRow = legacyRow();
        legacyRow.remove("lifeCount");

        assertThatThrownBy(() -> StatsPerformanceSummaryRowMapper.fromLegacyRow(legacyRow))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing performance summary field: lifeCount");
    }

    @Test
    @DisplayName("동적 지표 값이 숫자로 변환되지 않으면 DTO 변환이 실패한다")
    void fromLegacyRow_rejectsInvalidDynamicMetricValue() {
        Map<String, Object> legacyRow = legacyRow();
        legacyRow.put("교보생명_종신보험료", "금액아님");

        assertThatThrownBy(() -> StatsPerformanceSummaryRowMapper.fromLegacyRow(legacyRow))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Invalid performance summary metric value: 교보생명_종신보험료");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("buName", "강남사업단");
        row.put("hqName", "강남본부");
        row.put("brName", "서울지점");
        row.put("ctName", "센터A");
        row.put("tmName", "팀A");
        row.put("storeName", "홍길동");
        row.put("employeeCode", "E0001");
        row.put("employeeName", "홍길동");
        row.put("headCountTotal", 1);
        row.put("headCountActive", 1);
        row.put("activeRate", "100.0");
        row.put("lifeCount", 1L);
        row.put("lifeMonthlyPremium", 10000L);
        row.put("lifeFirstPremium", 120000L);
        row.put("lifeMonthlyInsurance", 10000L);
        row.put("lifeWholeLife", 120000L);
        row.put("lifeProtection", 0L);
        row.put("lifeCi", 0L);
        row.put("lifeExecutive", 0L);
        row.put("lifeTerm", 0L);
        row.put("lifeAnnuity", 0L);
        row.put("lifeAnnuitySavings", 0L);
        row.put("lifeVariableWholeLife", 0L);
        row.put("lifeVul", 0L);
        row.put("lifeVa", 0L);
        row.put("nonLifeCount", 0L);
        row.put("nonLifeMonthlyPremium", 0L);
        row.put("nonLifeFirstPremium", 0L);
        row.put("nonLifeMonthlyInsurance", 0L);
        row.put("nonLifeProtection", 0L);
        row.put("nonLifeAnnuity", 0L);
        row.put("nonLifeProperty", 0L);
        row.put("nonLifeSavings", 0L);
        row.put("autoCount", 0L);
        row.put("autoPremium", 0L);
        row.put("generalCount", 0L);
        row.put("generalPremium", 0L);
        return row;
    }
}
