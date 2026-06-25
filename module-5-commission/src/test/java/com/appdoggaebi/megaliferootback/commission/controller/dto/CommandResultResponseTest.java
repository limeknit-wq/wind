package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.Map;

class CommandResultResponseTest {

    @Test
    void serializesSimpleCommandResultWithoutOptionalCounts() {
        CommandResultResponse response = CommandResultResponse.ok("삭제 완료: 3건");

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("result").asBoolean()).isTrue();
        assertThat(json.get("message").asText()).isEqualTo("삭제 완료: 3건");
        assertThat(json.has("deletedCount")).isFalse();
        assertThat(json.has("deletedCounts")).isFalse();
    }

    @Test
    void serializesSingleDeletedCount() {
        CommandResultResponse response = CommandResultResponse.withDeletedCount("초기화 완료", 12);

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("deletedCount").asInt()).isEqualTo(12);
        assertThat(json.has("deletedCounts")).isFalse();
    }

    @Test
    void serializesDeletedCountsMapForDynamicTables() {
        Map<String, Integer> counts = new LinkedHashMap<>();
        counts.put("TEST_A", 1);
        counts.put("TEST_B", 2);

        CommandResultResponse response = CommandResultResponse.withDeletedCounts("TEST 테이블 초기화 완료", counts);

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("deletedCounts").get("TEST_A").asInt()).isEqualTo(1);
        assertThat(json.get("deletedCounts").get("TEST_B").asInt()).isEqualTo(2);
        assertThat(json.has("deletedCount")).isFalse();
    }
}
