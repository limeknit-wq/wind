package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class TransferFundExceptionDetailRowResponseTest {

    @Test
    void mapsEntityFieldsAndEnrichedNamesToResponse() {
        TransferFundExceptionDetailRowResponse response =
                TransferFundExceptionDetailRowResponse.fromEntity(entity(), "홍길동", "서울지사", "서초지점");

        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.paymentDeductionItem()).isEqualTo("기타지급");
        assertThat(response.paymentAmount()).isEqualTo(12000L);
        assertThat(response.deductionAmount()).isEqualTo(3000L);
        assertThat(response.remarks()).isEqualTo("메모");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가보험");
        assertThat(response.branchName()).isEqualTo("서울지사");
        assertThat(response.subBranchName()).isEqualTo("서초지점");
        assertThat(response.taxBaseYn()).isEqualTo("Y");
        assertThat(response.previousPaymentDeductionYn()).isEqualTo("N");
        assertThat(response.withholdingTaxDeductionYn()).isEqualTo("Y");
        assertThat(response.contributionReflectionYn()).isEqualTo("N");
        assertThat(response.collectionEmployee()).isEqualTo("E001");
    }

    @Test
    void serializesAmountsAsJsonNumbers() {
        TransferFundExceptionDetailRowResponse response =
                TransferFundExceptionDetailRowResponse.fromEntity(entity(), "홍길동", "서울지사", "서초지점");

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("paymentAmount").isNumber()).isTrue();
        assertThat(json.get("deductionAmount").isNumber()).isTrue();
    }

    private static PayCommissionException2 entity() {
        return PayCommissionException2.builder()
                .collectionEmployee("E001")
                .paymentDeductionItem("기타지급")
                .paymentAmount(12000L)
                .deductionAmount(3000L)
                .remarks("메모")
                .policyNumber("POL-001")
                .insuranceCompanyName("메가보험")
                .taxBaseYn("Y")
                .previousPaymentDeductionYn("N")
                .withholdingTaxDeductionYn("Y")
                .contributionReflectionYn("N")
                .build();
    }
}
