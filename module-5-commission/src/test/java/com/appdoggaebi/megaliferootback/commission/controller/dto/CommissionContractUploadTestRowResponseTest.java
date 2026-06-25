package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionContractUploadSO;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDateTime;

class CommissionContractUploadTestRowResponseTest {

    @Test
    void mapsTestEntityFieldsAndEnrichedNamesToResponse() {
        CommissionContractUploadTestRowResponse response =
                CommissionContractUploadTestRowResponse.fromEntity(entity(), "홍길동", "메가보험");

        assertThat(response.applyMonth()).isEqualTo("202401");
        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.commissionPosition()).isEqualTo("FC");
        assertThat(response.contractDate()).isEqualTo("20240101");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가보험");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.productType()).isEqualTo("장기");
        assertThat(response.premium()).isEqualTo(100000L);
        assertThat(response.convertedPremium()).isEqualTo(90000L);
        assertThat(response.convertedPremium2()).isEqualTo(80000L);
        assertThat(response.convertedPremium3()).isEqualTo(70000L);
        assertThat(response.efficiency()).isEqualTo(5000L);
        assertThat(response.productName()).isEqualTo("상품A");
        assertThat(response.paymentMethod()).isEqualTo("월납");
        assertThat(response.paymentDuration()).isEqualTo("20년");
        assertThat(response.contractStatus()).isEqualTo("정상");
        assertThat(response.statusChangeDate()).isEqualTo("20240201");
        assertThat(response.lastInstallment()).isEqualTo(12);
        assertThat(response.paymentType()).isEqualTo("분급");
        assertThat(response.installment2()).isEqualTo(3);
        assertThat(response.refundCommission()).isEqualTo(1500L);
        assertThat(response.refundRate()).isEqualTo(new BigDecimal("5.250"));
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31T10:20:30");
    }

    @Test
    void serializesLegacyMoneyKeyAsNumber() {
        JsonNode json = DtoTestSupport.tree(
                CommissionContractUploadTestRowResponse.fromEntity(entity(), "홍길동", "메가보험"));

        assertThat(json.get("refundCommission").isNumber()).isTrue();
        assertThat(json.get("registrar").asText()).isEqualTo("M9999");
    }

    private static TestCommissionContractUploadSO entity() {
        return TestCommissionContractUploadSO.builder()
                .colUnnamed("202401")
                .collectionEmployee("E001")
                .commissionPositionGrade("FC")
                .contractDate("20240101")
                .insuranceCompany("ISR101")
                .policyNumber("POL-001")
                .productCategory("장기")
                .premium(100000L)
                .convertedPremium(90000L)
                .conversion2(80000L)
                .conversion3(70000L)
                .Rate(5000L)
                .productName("상품A")
                .paymentMethod("월납")
                .colUnnamed2("20년")
                .contractStatus("정상")
                .statusChangeDate("20240201")
                .Installment(12)
                .paymentType("분급")
                .Installment2(3)
                .Commission(1500)
                .refundRate(new BigDecimal("5.250"))
                .registrar("M9999")
                .systemDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .build();
    }
}
