package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUploadSichaek;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

class CommissionSichaekOrgDetailRowResponseTest {

    @Test
    void mapsEntityFieldsAndEmployeeContextToResponse() {
        CommissionSichaekOrgDetailRowResponse response =
                CommissionSichaekOrgDetailRowResponse.fromEntity(sampleEntity(), "홍길동");

        assertThat(response.performanceMonth()).isEqualTo("202401");
        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.closing()).isEqualTo("202401");
        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.contractDate()).isEqualTo("20240101");
        assertThat(response.productName()).isEqualTo("상품A");
        assertThat(response.premium()).isEqualTo(100000);
        assertThat(response.convertedPremium()).isEqualTo(90000);
        assertThat(response.paymentInstallment()).isEqualTo(3);
        assertThat(response.paidCommission()).isEqualTo(80000L);
        assertThat(response.businessUnitCodeCode()).isEqualTo("BU01");
        assertThat(response.branchManagerCode()).isEqualTo("BM01");
        assertThat(response.subBranchCodeCode()).isEqualTo("SB01");
        assertThat(response.teamCode()).isEqualTo("TM01");
        assertThat(response.businessUnitCodeCommission()).isEqualTo(7000L);
        assertThat(response.branchManagerCommission()).isEqualTo(6000L);
        assertThat(response.subBranchCodeCommission()).isEqualTo(5000L);
        assertThat(response.teamCommission()).isEqualTo(4000L);
        assertThat(response.contractorName()).isEqualTo("계약자");
        assertThat(response.productCategory()).isEqualTo("보장성");
        assertThat(response.contractStatus()).isEqualTo("정상");
        assertThat(response.category()).isEqualTo("시책");
        assertThat(response.remarks()).isEqualTo("메모");
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31T10:20:30");
    }

    @Test
    void serializesDetailAmountsAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(
                CommissionSichaekOrgDetailRowResponse.fromEntity(sampleEntity(), "홍길동"));

        assertThat(json.get("paidCommission").isNumber()).isTrue();
        assertThat(json.get("employeeCode").asText()).isEqualTo("E001");
    }

    private static TestCommissionGMaintenancePaymentOUploadSichaek sampleEntity() {
        return TestCommissionGMaintenancePaymentOUploadSichaek.builder()
                .closing("202401")
                .seq(10)
                .collectionEmployeeCode("E001")
                .insuranceCompanyCode("ISR101")
                .policyNumber("POL-001")
                .contractDate("20240101")
                .productName("상품A")
                .premium(100000)
                .convertedPremium(90000)
                .paymentInstallment(3)
                .paidCommission(80000L)
                .businessUnitCodeCode("BU01")
                .branchManagerCode("BM01")
                .subBranchCodeCode("SB01")
                .teamCode("TM01")
                .businessUnitCodeCommission(7000L)
                .branchManagerCommission(6000L)
                .subBranchCodeCommission(5000L)
                .teamCommission(4000L)
                .contractorName("계약자")
                .productCategory("보장성")
                .contractStatus("정상")
                .category("시책")
                .remarks("메모")
                .registrar("M9999")
                .systemDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .build();
    }
}
