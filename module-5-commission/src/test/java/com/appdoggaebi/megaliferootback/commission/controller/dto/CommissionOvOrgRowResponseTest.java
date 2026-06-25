package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.Fav5OvPAYRATE;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDateTime;

class CommissionOvOrgRowResponseTest {

    @Test
    void mapsEntityFieldsToResponse() {
        CommissionOvOrgRowResponse response = CommissionOvOrgRowResponse.fromEntity(entity());

        assertThat(response.serialNumber()).isEqualTo(1L);
        assertThat(response.storeCode()).isEqualTo("S001");
        assertThat(response.colUnnamed()).isEqualTo("202401");
        assertThat(response.colUnnamed2()).isEqualTo("202412");
        assertThat(response.category()).isEqualTo("정상");
        assertThat(response.grade()).isEqualTo("A");
        assertThat(response.colUnnamed3()).isEqualTo(1000L);
        assertThat(response.colUnnamed4()).isEqualTo(2000L);
        assertThat(response.paymentRate()).isEqualTo(new BigDecimal("12.3400"));
        assertThat(response.amount()).isEqualTo(50000L);
        assertThat(response.registrar()).isEqualTo("admin");
        assertThat(response.registerDate()).isEqualTo("2024-01-02T03:04:05");
        assertThat(response.modifier()).isEqualTo("modifier");
        assertThat(response.modifyDate()).isEqualTo("2024-02-03T04:05:06");
    }

    @Test
    void serializesRateAndAmountAsJsonNumbers() {
        CommissionOvOrgRowResponse response = CommissionOvOrgRowResponse.fromEntity(entity());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("paymentRate").isNumber()).isTrue();
        assertThat(json.get("amount").isNumber()).isTrue();
    }

    private static Fav5OvPAYRATE entity() {
        return Fav5OvPAYRATE.builder()
                .serialNumber(1L)
                .storeCode("S001")
                .colUnnamed("202401")
                .colUnnamed2("202412")
                .category("정상")
                .grade("A")
                .colUnnamed3(1000L)
                .colUnnamed4(2000L)
                .paymentRate(new BigDecimal("12.3400"))
                .amount(50000L)
                .registrar("admin")
                .registerDate(LocalDateTime.of(2024, 1, 2, 3, 4, 5))
                .modifier("modifier")
                .modifyDate(LocalDateTime.of(2024, 2, 3, 4, 5, 6))
                .build();
    }
}
