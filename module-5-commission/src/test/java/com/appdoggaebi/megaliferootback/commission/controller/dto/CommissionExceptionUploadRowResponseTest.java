package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.common.testEntity.TestPayCommissionException2;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

class CommissionExceptionUploadRowResponseTest {

    @Test
    void mapsTestEntityFieldsToResponse() {
        CommissionExceptionUploadRowResponse response =
                CommissionExceptionUploadRowResponse.fromEntity(entity());

        assertThat(response.performanceMonth()).isEqualTo("202401");
        assertThat(response.serialNumber()).isEqualTo(7L);
        assertThat(response.exceptionType()).isEqualTo("수입");
        assertThat(response.registerEmployeeCode()).isEqualTo("M0001");
        assertThat(response.excelRegistrationYn()).isEqualTo("Y");
        assertThat(response.branchManagerCode()).isEqualTo("BM01");
        assertThat(response.collectionEmployee()).isEqualTo("FC01");
        assertThat(response.paymentAmount()).isEqualTo(10000L);
        assertThat(response.deductionAmount()).isEqualTo(3000L);
        assertThat(response.taxBaseYn()).isEqualTo("Y");
        assertThat(response.previousPaymentDeductionYn()).isEqualTo("N");
        assertThat(response.withholdingTaxDeductionYn()).isEqualTo("Y");
        assertThat(response.paymentDeductionItem()).isEqualTo("기타지급");
        assertThat(response.remarks()).isEqualTo("메모");
        assertThat(response.directReflection()).isEqualTo("N");
        assertThat(response.contributionReflectionYn()).isEqualTo("Y");
        assertThat(response.policyYn()).isEqualTo("N");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.insuranceCompanyName()).isEqualTo("보험사");
        assertThat(response.headquartersCode()).isEqualTo("HQ01");
        assertThat(response.branchCode()).isEqualTo("BR01");
        assertThat(response.subBranchCode()).isEqualTo("SB01");
        assertThat(response.centerCode()).isEqualTo("CT01");
        assertThat(response.teamCode()).isEqualTo("TM01");
        assertThat(response.registerDate()).isEqualTo("2026-01-31T10:20:30");
        assertThat(response.modifyDate()).isEqualTo("2026-02-01T10:20:30");
    }

    @Test
    void serializesAmountsAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(CommissionExceptionUploadRowResponse.fromEntity(entity()));

        assertThat(json.get("paymentAmount").isNumber()).isTrue();
        assertThat(json.get("deductionAmount").isNumber()).isTrue();
        assertThat(json.get("insuranceCompanyCode").asText()).isEqualTo("ISR101");
    }

    private static TestPayCommissionException2 entity() {
        return TestPayCommissionException2.builder()
                .performanceMonth("202401")
                .serialNumber(7L)
                .exceptionType("수입")
                .registerEmployeeCode("M0001")
                .excelRegistrationYn("Y")
                .branchManagerCode("BM01")
                .collectionEmployee("FC01")
                .paymentAmount(10000L)
                .deductionAmount(3000L)
                .taxBaseYn("Y")
                .previousPaymentDeductionYn("N")
                .withholdingTaxDeductionYn("Y")
                .paymentDeductionItem("기타지급")
                .remarks("메모")
                .directReflection("N")
                .contributionReflectionYn("Y")
                .policyYn("N")
                .policyNumber("POL-001")
                .insuranceCompanyCode("ISR101")
                .insuranceCompanyName("보험사")
                .headquartersCode("HQ01")
                .branchCode("BR01")
                .subBranchCode("SB01")
                .centerCode("CT01")
                .teamCode("TM01")
                .registerDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .modifyDate(LocalDateTime.of(2026, 2, 1, 10, 20, 30))
                .build();
    }
}
