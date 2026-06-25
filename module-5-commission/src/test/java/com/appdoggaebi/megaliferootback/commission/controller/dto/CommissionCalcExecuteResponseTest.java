package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.Map;

class CommissionCalcExecuteResponseTest {

    @Test
    void mapsLegacyExecutionResult() {
        Map<String, Object> legacy = new LinkedHashMap<>();
        legacy.put("result", true);
        legacy.put("message", "수수료집계 완료");
        legacy.put("detailCount", 20);
        legacy.put("summaryCount", 7);
        legacy.put("spElapsedMs", 1200L);
        legacy.put("totalElapsedMs", 1300L);
        legacy.put("legacyDetailCount", 19);
        legacy.put("legacySummaryCount", 6);

        CommissionCalcExecuteResponse response = CommissionCalcExecuteResponse.fromLegacy(legacy);

        assertThat(response.result()).isTrue();
        assertThat(response.message()).isEqualTo("수수료집계 완료");
        assertThat(response.detailCount()).isEqualTo(20);
        assertThat(response.summaryCount()).isEqualTo(7);
        assertThat(response.spElapsedMs()).isEqualTo(1200L);
        assertThat(response.totalElapsedMs()).isEqualTo(1300L);
        assertThat(response.legacyDetailCount()).isEqualTo(19);
        assertThat(response.legacySummaryCount()).isEqualTo(6);
    }

    @Test
    void omitsLegacyCountsWhenNewModeDoesNotReturnThem() {
        CommissionCalcExecuteResponse response = new CommissionCalcExecuteResponse(
                true,
                "수수료집계 완료",
                20,
                7,
                1200L,
                1300L,
                null,
                null
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("result").asBoolean()).isTrue();
        assertThat(json.get("detailCount").asInt()).isEqualTo(20);
        assertThat(json.get("summaryCount").asInt()).isEqualTo(7);
        assertThat(json.get("spElapsedMs").asLong()).isEqualTo(1200L);
        assertThat(json.get("totalElapsedMs").asLong()).isEqualTo(1300L);
        assertThat(json.has("legacyDetailCount")).isFalse();
        assertThat(json.has("legacySummaryCount")).isFalse();
    }
}
