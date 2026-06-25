package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class TransferFundSpecRowResponseTest {

    @Test
    void mapsLegacyRepositoryAliasToTypedNumericResponse() {
        Map<String, Object> row = legacyRow();

        TransferFundSpecRowResponse response = TransferFundSpecRowResponse.fromLegacyRow(row);

        assertThat(response.partnerCompany()).isEqualTo("ISR101");
        assertThat(response.insurerName()).isEqualTo("ISR101");
        assertThat(response.insurerType()).isEqualTo("생보");
        assertThat(response.detailType()).isEqualTo("유지");
        assertThat(response.count()).isEqualTo(3L);
        assertThat(response.premium()).isEqualTo(new BigDecimal("100000"));
        assertThat(response.convertedPremium()).isEqualTo(new BigDecimal("70000"));
        assertThat(response.commission()).isEqualTo(new BigDecimal("12000"));
    }

    @Test
    void serializesAmountsAsJsonNumbers() {
        TransferFundSpecRowResponse response = TransferFundSpecRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("premium").isNumber()).isTrue();
        assertThat(json.get("convertedPremium").isNumber()).isTrue();
        assertThat(json.get("commission").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("commission");

        assertThatThrownBy(() -> TransferFundSpecRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing transfer fund spec field: commission");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("partnerCompany", "ISR101");
        row.put("insurerType", "생보");
        row.put("detailType", "유지");
        row.put("count", 3L);
        row.put("premium", 100000L);
        row.put("convertedPremium", 70000L);
        row.put("commission", 12000L);
        return row;
    }
}
