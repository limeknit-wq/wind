package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class TransferFundInsurerDetailRowResponseTest {

    @Test
    void mapsLegacyRepositoryAliasToTypedNumericResponse() {
        TransferFundInsurerDetailRowResponse response =
                TransferFundInsurerDetailRowResponse.fromLegacyRow(legacyRow());

        assertThat(response.commissionName()).isEqualTo("초회수수료");
        assertThat(response.firstCommission()).isEqualTo(new BigDecimal("10000"));
        assertThat(response.maintenanceCommission()).isEqualTo(new BigDecimal("3000"));
        assertThat(response.total()).isEqualTo(new BigDecimal("13000"));
    }

    @Test
    void serializesCommissionsAsJsonNumbers() {
        TransferFundInsurerDetailRowResponse response =
                TransferFundInsurerDetailRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("firstCommission").isNumber()).isTrue();
        assertThat(json.get("maintenanceCommission").isNumber()).isTrue();
        assertThat(json.get("total").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("total");

        assertThatThrownBy(() -> TransferFundInsurerDetailRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing transfer fund insurer-detail field: total");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("commissionName", "초회수수료");
        row.put("firstCommission", 10000L);
        row.put("maintenanceCommission", 3000L);
        row.put("total", 13000L);
        return row;
    }
}
