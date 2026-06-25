package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.Map;

class CommissionSichaekOrgSummaryRowResponseTest {

    @Test
    void mapsSpecFieldsFromLegacyRow() {
        CommissionSichaekOrgSummaryRowResponse response =
                CommissionSichaekOrgSummaryRowResponse.fromLegacyRow(row());

        assertThat(response.performanceMonth()).isEqualTo("202401");
        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.employmentStatus()).isEqualTo("재직");
        assertThat(response.count()).isEqualTo(3L);
        assertThat(response.premiumSum()).isEqualTo(100000L);
        assertThat(response.convertedPremiumSum()).isEqualTo(90000L);
        assertThat(response.paidCommissionSum()).isEqualTo(80000L);
        assertThat(response.buCommissionSum()).isEqualTo(7000L);
        assertThat(response.branchCommissionSum()).isEqualTo(6000L);
        assertThat(response.subBranchCommissionSum()).isEqualTo(5000L);
        assertThat(response.teamCommissionSum()).isEqualTo(4000L);
    }

    @Test
    void serializesAggregationValuesAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(CommissionSichaekOrgSummaryRowResponse.fromLegacyRow(row()));

        assertThat(json.get("count").isNumber()).isTrue();
        assertThat(json.get("premiumSum").isNumber()).isTrue();
        assertThat(json.get("employmentStatus").asText()).isEqualTo("재직");
    }

    private static Map<String, Object> row() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("performanceMonth", "202401");
        row.put("employeeCode", "E001");
        row.put("employeeName", "홍길동");
        row.put("employmentStatus", "재직");
        row.put("count", 3);
        row.put("premiumSum", 100000);
        row.put("convertedPremiumSum", 90000L);
        row.put("paidCommissionSum", 80000);
        row.put("buCommissionSum", 7000L);
        row.put("branchCommissionSum", 6000);
        row.put("subBranchCommissionSum", 5000L);
        row.put("teamCommissionSum", 4000);
        return row;
    }
}
