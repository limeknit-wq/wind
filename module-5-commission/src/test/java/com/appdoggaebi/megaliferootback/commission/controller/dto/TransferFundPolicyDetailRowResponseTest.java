package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

class TransferFundPolicyDetailRowResponseTest {

    @Test
    void mapsFixedLegacyAliasesAndDynamicCommissionColumnsToTypedResponse() {
        TransferFundPolicyDetailRowResponse response =
                TransferFundPolicyDetailRowResponse.fromLegacyRow(legacyRow());

        assertThat(response.employeeCode()).isEqualTo("E001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.branchCode()).isEqualTo("B001");
        assertThat(response.branchName()).isEqualTo("서울지사");
        assertThat(response.subBranchCode()).isEqualTo("S001");
        assertThat(response.subBranchName()).isEqualTo("서초지점");
        assertThat(response.performanceMonth()).isEqualTo("202401");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.contractCode()).isEqualTo("CON-001");
        assertThat(response.paymentInstallment()).isEqualTo("1");
        assertThat(response.status()).isEqualTo("정상");
        assertThat(response.monthStartType()).isEqualTo("초회");
        assertThat(response.detailType()).isEqualTo("초회");
        assertThat(response.organizationName()).isEqualTo("서울조직");
        assertThat(response.recruitEmployee()).isEqualTo("모집자");
        assertThat(response.collectionEmployee()).isEqualTo("수금자");
        assertThat(response.contractDate()).isEqualTo("20240101");
        assertThat(response.contractorName()).isEqualTo("계약자");
        assertThat(response.paymentMethod()).isEqualTo("월납");
        assertThat(response.productName()).isEqualTo("상품A");
        assertThat(response.insuranceType()).isEqualTo("보종A");
        assertThat(response.premium()).isEqualTo(new BigDecimal("100000"));
        assertThat(response.convertedPremium()).isEqualTo(new BigDecimal("85000"));
        assertThat(response.lastPaymentDate()).isEqualTo("20240201");
        assertThat(response.category()).isEqualTo("정상");
        assertThat(response.detailCategory()).isEqualTo("상세");
        assertThat(response.ledgerTableName()).isEqualTo("Pay_메가보험");
        assertThat(response.remarks()).isEqualTo("비고");
        assertThat(response.registrar()).isEqualTo("admin");
        assertThat(response.systemDate()).isEqualTo("2024-01-02T03:04:05");
        assertThat(response.commissionCells()).isEqualTo(
                List.of(
                        new TransferFundPolicyCommissionCellResponse("효율성적", new BigDecimal("7000")),
                        new TransferFundPolicyCommissionCellResponse("DGAP", new BigDecimal("1200.5"))
                )
        );
    }

    @Test
    void serializesAmountFieldsAsJsonNumbers() {
        TransferFundPolicyDetailRowResponse response =
                TransferFundPolicyDetailRowResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("premium").isNumber()).isTrue();
        assertThat(json.get("convertedPremium").isNumber()).isTrue();
        assertThat(json.get("commissionCells").get(0).get("amount").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredAlias() {
        Map<String, Object> row = legacyRow();
        row.remove("policyNumber");

        assertThatThrownBy(() -> TransferFundPolicyDetailRowResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing transfer fund policy-detail field: policyNumber");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("employeeCode", "E001");
        row.put("employeeName", "홍길동");
        row.put("branchCode", "B001");
        row.put("branchName", "서울지사");
        row.put("subBranchCode", "S001");
        row.put("subBranchName", "서초지점");
        row.put("performanceMonth", "202401");
        row.put("policyNumber", "POL-001");
        row.put("contractCode", "CON-001");
        row.put("paymentInstallment", 1);
        row.put("status", "정상");
        row.put("monthStartType", "초회");
        row.put("detailType", "초회");
        row.put("organizationName", "서울조직");
        row.put("recruitEmployee", "모집자");
        row.put("collectionEmployee", "수금자");
        row.put("contractDate", "20240101");
        row.put("contractorName", "계약자");
        row.put("paymentMethod", "월납");
        row.put("productName", "상품A");
        row.put("insuranceType", "보종A");
        row.put("premium", 100000L);
        row.put("convertedPremium", new BigDecimal("85000"));
        row.put("lastPaymentDate", "20240201");
        row.put("category", "정상");
        row.put("detailCategory", "상세");
        row.put("ledgerTableName", "Pay_메가보험");
        row.put("remarks", "비고");
        row.put("registrar", "admin");
        row.put("systemDate", "2024-01-02T03:04:05");
        row.put("효율성적", 7000L);
        row.put("DGAP", "1200.5");
        return row;
    }
}
