package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUpload;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

class CommissionMaintenanceUploadRowResponseTest {

    @Test
    void mapsEntityFieldsToResponse() {
        CommissionMaintenanceUploadRowResponse response =
                CommissionMaintenanceUploadRowResponse.fromEntity(sampleEntity());

        assertThat(response.closing()).isEqualTo("202601");
        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.collectionEmployeeCode()).isEqualTo("M0001");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR1001");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.contractDate()).isEqualTo("20260115");
        assertThat(response.productName()).isEqualTo("테스트상품");
        assertThat(response.premium()).isEqualTo(100000);
        assertThat(response.convertedPremium()).isEqualTo(80000);
        assertThat(response.paymentInstallment()).isEqualTo(3);
        assertThat(response.paidCommission()).isEqualTo(12345L);
        assertThat(response.businessUnitCodeCode()).isEqualTo("BU01");
        assertThat(response.branchManagerCode()).isEqualTo("BRM01");
        assertThat(response.subBranchCodeCode()).isEqualTo("SBC01");
        assertThat(response.teamCode()).isEqualTo("TM01");
        assertThat(response.businessUnitCodeCommission()).isEqualTo(3000L);
        assertThat(response.branchManagerCommission()).isEqualTo(2000L);
        assertThat(response.subBranchCodeCommission()).isEqualTo(1000L);
        assertThat(response.teamCommission()).isEqualTo(500L);
        assertThat(response.contractorName()).isEqualTo("계약자");
        assertThat(response.productCategory()).isEqualTo("보장성");
        assertThat(response.contractStatus()).isEqualTo("정상");
        assertThat(response.category()).isEqualTo("초회");
        assertThat(response.remarks()).isEqualTo("검증");
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31T10:20:30");
    }

    @Test
    void serializesLegacyEntityKeyNames() {
        JsonNode json = DtoTestSupport.tree(CommissionMaintenanceUploadRowResponse.fromEntity(sampleEntity()));

        assertThat(json.get("closing").asText()).isEqualTo("202601");
        assertThat(json.get("businessUnitCodeCode").asText()).isEqualTo("BU01");
        assertThat(json.get("subBranchCodeCode").asText()).isEqualTo("SBC01");
        assertThat(json.get("businessUnitCodeCommission").asLong()).isEqualTo(3000L);
        assertThat(json.get("systemDate").asText()).isEqualTo("2026-01-31T10:20:30");
    }

    private static TestCommissionGMaintenancePaymentOUpload sampleEntity() {
        return TestCommissionGMaintenancePaymentOUpload.builder()
                .closing("202601")
                .seq(10)
                .collectionEmployeeCode("M0001")
                .insuranceCompanyCode("ISR1001")
                .policyNumber("POL123")
                .contractDate("20260115")
                .productName("테스트상품")
                .premium(100000)
                .convertedPremium(80000)
                .paymentInstallment(3)
                .paidCommission(12345L)
                .businessUnitCodeCode("BU01")
                .branchManagerCode("BRM01")
                .subBranchCodeCode("SBC01")
                .teamCode("TM01")
                .businessUnitCodeCommission(3000L)
                .branchManagerCommission(2000L)
                .subBranchCodeCommission(1000L)
                .teamCommission(500L)
                .contractorName("계약자")
                .productCategory("보장성")
                .contractStatus("정상")
                .category("초회")
                .remarks("검증")
                .registrar("M9999")
                .systemDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .build();
    }
}
