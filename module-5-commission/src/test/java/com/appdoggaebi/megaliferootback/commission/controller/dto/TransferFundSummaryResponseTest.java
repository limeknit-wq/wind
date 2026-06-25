package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;

class TransferFundSummaryResponseTest {

    @Test
    void serializesLegacyKoreanKeysWithNumericAmount() throws Exception {
        TransferFundSummaryResponse response = TransferFundSummaryResponse.of(
                "수입수수료",
                "① 수입수수료",
                1000L,
                ""
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("항목명").asText()).isEqualTo("수입수수료");
        assertThat(json.get("항목상세").asText()).isEqualTo("① 수입수수료");
        assertThat(json.get("금액").isNumber()).isTrue();
        assertThat(response.amount()).isEqualTo(new BigDecimal("1000"));
        assertThat(json.has("구분")).isFalse();
    }

    @Test
    void serializesCategoryWhenPresent() throws Exception {
        TransferFundSummaryResponse response = TransferFundSummaryResponse.of(
                "분담금반영",
                "② 분담금 반영",
                -300L,
                "과표"
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("구분").asText()).isEqualTo("과표");
        assertThat(json.get("금액").asInt()).isEqualTo(-300);
    }
}
