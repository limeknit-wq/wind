package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

class CommissionIncomeRuleResponsesTest {

    @Test
    void conversionRegulationRowsRemainMapAccessibleJson() {
        JsonNode row = serializedFirstRow(CommissionIncomeConversionRuleResponse.fromLegacyRow(conversionRow()));

        assertThat(row.get("headquartersCode").asText()).isEqualTo("HQ01");
        assertThat(row.get("insuranceCompanyCode").asText()).isEqualTo("ISR1001");
        assertThat(row.get("adjustmentRate").isNumber()).isTrue();
        assertThat(row.get("adjustmentRate").decimalValue()).isEqualByComparingTo(new BigDecimal("12.345"));
        assertThat(row.get("endType").asText()).isEqualTo("N");
    }

    @Test
    void refundRegulationRowsExposeDynamicRefundRates() {
        JsonNode row = serializedFirstRow(CommissionIncomeRefundRuleResponse.fromLegacyRow(refundRow(24, true)));

        assertThat(row.get("productDetailType").asText()).isEqualTo("장기");
        assertThat(row.get("positionGrade").asText()).isEqualTo("FC");
        assertThat(row.get("refundRate2").decimalValue()).isEqualByComparingTo(new BigDecimal("2.100"));
        assertThat(row.get("refundRate24").decimalValue()).isEqualByComparingTo(new BigDecimal("24.100"));
    }

    @Test
    void performanceRegulationRowsExposeRangeAndRateFields() {
        JsonNode row = serializedFirstRow(CommissionIncomePerformanceRuleResponse.fromLegacyRow(performanceRow()));

        assertThat(row.get("commissionName").asText()).isEqualTo("성과수수료");
        assertThat(row.get("startRange").asInt()).isEqualTo(10);
        assertThat(row.get("endRange").asInt()).isEqualTo(20);
        assertThat(row.get("commissionRate").asInt()).isEqualTo(15);
    }

    @Test
    void refundStandardRowsExposeStandardRefundRatesWithoutProductDetailType() {
        JsonNode row = serializedFirstRow(CommissionRefundStandardRowResponse.fromLegacyRow(refundRow(36, false)));

        assertThat(row.has("productDetailType")).isFalse();
        assertThat(row.get("insuranceCompanyCode").asText()).isEqualTo("ISR1001");
        assertThat(row.get("refundRate2").decimalValue()).isEqualByComparingTo(new BigDecimal("2.100"));
        assertThat(row.get("refundRate36").decimalValue()).isEqualByComparingTo(new BigDecimal("36.100"));
    }

    private static JsonNode serializedFirstRow(Object responseRow) {
        JsonNode json = DtoTestSupport.tree(CommissionApiResponse.success("조회 성공", List.of(responseRow)));

        assertThat(json.get("result").asBoolean()).isTrue();
        assertThat(json.get("message").asText()).isEqualTo("조회 성공");
        assertThat(json.get("totalElements").asLong()).isEqualTo(1L);
        return json.get("content").get(0);
    }

    private static Map<String, Object> conversionRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("본부", "HQ01");
        row.put("지사", "BR01");
        row.put("지점", "SB01");
        row.put("보험사코드", "ISR1001");
        row.put("보험사구분", "생보");
        row.put("상품구분", "보장성");
        row.put("납입시작", 1);
        row.put("납입종료", 12);
        row.put("납입주기", "월납");
        row.put("상품코드", "P001");
        row.put("상품명", "상품명");
        row.put("지급기준", "납입");
        row.put("시작일자", "20260101");
        row.put("종료일자", "20261231");
        row.put("SEQ", 101);
        row.put("조정율", new BigDecimal("12.345"));
        row.put("종료구분", "N");
        row.put("등록자", "M9999");
        row.put("시스템일자", "2026-01-31T10:20:30");
        return row;
    }

    private static Map<String, Object> refundRow(int maxRate, boolean includeProductDetailType) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("SEQ", 201);
        row.put("본부", "HQ01");
        row.put("지사", "BR01");
        row.put("지점", "SB01");
        row.put("보험사코드", "ISR1001");
        row.put("보험사구분", "생보");
        row.put("상품구분", "보장성");
        if (includeProductDetailType) {
            row.put("상품상세구분", "장기");
        }
        row.put("직급", "FC");
        row.put("시작일자", "20260101");
        row.put("종료일자", "20261231");
        row.put("지급구분", "선지급");
        IntStream.rangeClosed(2, maxRate)
                .forEach(i -> row.put("환수율" + i, new BigDecimal(i + ".100")));
        row.put("비고", "비고");
        row.put("종료구분", "N");
        row.put("등록자", "M9999");
        row.put("시스템일자", "2026-02-28T09:10:11");
        return row;
    }

    private static Map<String, Object> performanceRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("SEQ", 301);
        row.put("본부", "HQ01");
        row.put("지사", "BR01");
        row.put("지점", "SB01");
        row.put("보험사구분", "생보");
        row.put("상품구분", "보장성");
        row.put("수수료명", "성과수수료");
        row.put("시작일자", "20260101");
        row.put("종료일자", "20261231");
        row.put("시작구간", 10);
        row.put("종료구간", 20);
        row.put("지급구분", "선지급");
        row.put("율구분", "정률");
        row.put("수수료율", 15);
        row.put("비고", "비고");
        row.put("종료구분", "N");
        row.put("등록자", "M9999");
        row.put("시스템일자", "2026-03-31T08:09:10");
        return row;
    }
}
