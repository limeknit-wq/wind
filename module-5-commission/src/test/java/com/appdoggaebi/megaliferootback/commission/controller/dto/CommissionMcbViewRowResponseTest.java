package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionMcbViewRowResponseTest {

    @Test
    void mapsLegacyRepositoryAliasesToResponse() {
        CommissionMcbViewRowResponse response = CommissionMcbViewRowResponse.fromLegacyRow(legacyRow());

        assertThat(response.headquartersCode()).isEqualTo("H001");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.startDate()).isEqualTo("20240101");
        assertThat(response.endDate()).isEqualTo("99991231");
        assertThat(response.productInsuranceType()).isEqualTo("장기");
        assertThat(response.totalPaymentInstallment()).isEqualTo(60);
        assertThat(response.advancePaymentMonth()).isEqualTo(1);
        assertThat(response.insuranceCompanyName()).isEqualTo("메가보험");
        assertThat(response.payRate01()).isEqualTo(new BigDecimal("1.100"));
        assertThat(response.payRate60()).isEqualTo(new BigDecimal("60.6000"));
    }

    @Test
    void serializesPayRatesAsJsonNumbers() {
        CommissionMcbViewRowResponse response = CommissionMcbViewRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("payRate01").isNumber()).isTrue();
        assertThat(json.get("payRate60").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("payRate60");

        assertThatThrownBy(() -> CommissionMcbViewRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing MCB view field: payRate60");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("headquartersCode", "H001");
        row.put("insuranceCompanyCode", "ISR101");
        row.put("startDate", "20240101");
        row.put("endDate", "99991231");
        row.put("productInsuranceType", "장기");
        row.put("totalPaymentInstallment", 60);
        row.put("advancePaymentMonth", 1);
        row.put("insuranceCompanyName", "메가보험");
        for (int i = 1; i <= 60; i++) {
            row.put(String.format("payRate%02d", i), new BigDecimal(i + "." + i + "00"));
        }
        return row;
    }
}
