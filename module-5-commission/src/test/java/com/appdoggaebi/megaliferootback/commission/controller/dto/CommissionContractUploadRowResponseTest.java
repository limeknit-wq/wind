package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionContractUpload;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionContractUploadRowResponseTest {

    @Test
    void mapsEntityFieldsAndEnrichedNamesToResponse() {
        CommissionContractUploadRowResponse response =
                CommissionContractUploadRowResponse.fromEntity(entity(), "홍길동", "메가보험");

        assertThat(response.applyMonth()).isEqualTo("202401");
        assertThat(response.headquartersCode()).isEqualTo("H001");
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
        assertThat(response.contractor()).isEqualTo("계약자");
        assertThat(response.refundCommission()).isEqualTo(1500L);
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31T10:20:30");
    }

    @Test
    void mapsIncomeUploadSearchRowToResponse() {
        CommissionContractUploadRowResponse response =
                CommissionContractUploadRowResponse.fromIncomeSearchRow(incomeSearchRow());

        assertThat(response.applyMonth()).isEqualTo("202402");
        assertThat(response.employeeCode()).isEqualTo("E002");
        assertThat(response.employeeName()).isEqualTo("김계약");
        assertThat(response.commissionPosition()).isEqualTo("FC");
        assertThat(response.contractDate()).isEqualTo("20240201");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR102");
        assertThat(response.insuranceCompanyName()).isEqualTo("보험사");
        assertThat(response.policyNumber()).isEqualTo("POL-002");
        assertThat(response.productType()).isEqualTo("보장성");
        assertThat(response.premium()).isEqualTo(200000L);
        assertThat(response.convertedPremium()).isEqualTo(190000L);
        assertThat(response.convertedPremium2()).isEqualTo(180000L);
        assertThat(response.convertedPremium3()).isEqualTo(170000L);
        assertThat(response.efficiency()).isEqualTo(6000L);
        assertThat(response.productName()).isEqualTo("상품B");
        assertThat(response.paymentMethod()).isEqualTo("월납");
        assertThat(response.paymentDuration()).isEqualTo("10년");
        assertThat(response.contractStatus()).isEqualTo("정상");
        assertThat(response.statusChangeDate()).isEqualTo("20240301");
        assertThat(response.lastInstallment()).isEqualTo(24);
        assertThat(response.paymentType()).isEqualTo("일시");
        assertThat(response.installment2()).isEqualTo(2);
        assertThat(response.refundCommission()).isEqualTo(2500L);
        assertThat(response.refundRate()).isEqualTo(new BigDecimal("12.345"));
        assertThat(response.registrar()).isEqualTo("M8888");
        assertThat(response.systemDate()).isEqualTo("2026-02-28T11:22:33");
    }

    @Test
    void serializesMoneyAndInstallmentsAsJsonNumbers() {
        CommissionContractUploadRowResponse response =
                CommissionContractUploadRowResponse.fromEntity(entity(), "홍길동", "메가보험");

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("premium").isNumber()).isTrue();
        assertThat(json.get("convertedPremium").isNumber()).isTrue();
        assertThat(json.get("lastInstallment").isNumber()).isTrue();
    }

    @Test
    void omitsUnavailableContractorForIncomeSearchRows() {
        JsonNode json = DtoTestSupport.tree(
                CommissionContractUploadRowResponse.fromIncomeSearchRow(incomeSearchRow()));

        assertThat(json.has("contractor")).isFalse();
        assertThat(json.get("registrar").asText()).isEqualTo("M8888");
    }

    private static CommissionContractUpload entity() {
        return CommissionContractUpload.builder()
                .colUnnamed("202401")
                .headquartersCode("H001")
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
                .payment("분급")
                .Installment2(3)
                .contractor("계약자")
                .refundCommission(1500L)
                .registrar("M9999")
                .systemDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .build();
    }

    private static Map<String, Object> incomeSearchRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("적용월", "202402");
        row.put("수금사원", "E002");
        row.put("사원명", "김계약");
        row.put("수수료직급", "FC");
        row.put("계약일자", "20240201");
        row.put("보험사코드", "ISR102");
        row.put("보험사명", "보험사");
        row.put("증권번호", "POL-002");
        row.put("상품종류", "보장성");
        row.put("보험료", 200000);
        row.put("환산보험료", 190000L);
        row.put("환산2차", 180000);
        row.put("환산3차", 170000L);
        row.put("효율성적", 6000);
        row.put("상품명", "상품B");
        row.put("납입방법", "월납");
        row.put("납입기간", "10년");
        row.put("계약상태", "정상");
        row.put("상태변경일자", "20240301");
        row.put("종납회차", 24L);
        row.put("지급구분", "일시");
        row.put("분급회차", 2);
        row.put("수입수수료", 2500);
        row.put("환수율", new BigDecimal("12.345"));
        row.put("등록자", "M8888");
        row.put("시스템일자", LocalDateTime.of(2026, 2, 28, 11, 22, 33));
        return row;
    }
}
