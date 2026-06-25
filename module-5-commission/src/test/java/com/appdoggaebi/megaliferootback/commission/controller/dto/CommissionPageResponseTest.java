package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;

class CommissionPageResponseTest {

    @Test
    void createsLegacyPaginationEnvelope() {
        CommissionPageResponse<String> response =
                CommissionPageResponse.page("조회 성공", List.of("row"), 101L, 2, 50);

        assertThat(response.result()).isTrue();
        assertThat(response.totalElements()).isEqualTo(101L);
        assertThat(response.page()).isEqualTo(2);
        assertThat(response.size()).isEqualTo(50);
        assertThat(response.totalPages()).isEqualTo(3);
    }

    @Test
    void serializesEnvelopeKeysInLegacyShape() {
        JsonNode json = DtoTestSupport.tree(
                CommissionPageResponse.page("조회 성공", List.of("row"), 1L, 0, 100));

        assertThat(json.get("result").asBoolean()).isTrue();
        assertThat(json.get("message").asText()).isEqualTo("조회 성공");
        assertThat(json.get("totalElements").asLong()).isEqualTo(1L);
        assertThat(json.get("page").asInt()).isEqualTo(0);
        assertThat(json.get("size").asInt()).isEqualTo(100);
        assertThat(json.get("totalPages").asInt()).isEqualTo(1);
    }
}
