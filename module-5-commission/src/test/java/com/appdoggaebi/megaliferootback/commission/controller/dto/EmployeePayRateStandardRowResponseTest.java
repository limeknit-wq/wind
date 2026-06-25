package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayMaintenanceRegulationStdEmployee;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDateTime;

class EmployeePayRateStandardRowResponseTest {

    @Test
    void mapsEntityFieldsToResponse() {
        PayMaintenanceRegulationStdEmployee entity = sampleEntity();

        EmployeePayRateStandardRowResponse response = EmployeePayRateStandardRowResponse.fromEntity(entity);

        assertThat(response.seq()).isEqualTo(7);
        assertThat(response.headquartersCode()).isEqualTo("HQ01");
        assertThat(response.branchCode()).isEqualTo("BR01");
        assertThat(response.subBranchCode()).isEqualTo("SB01");
        assertThat(response.teamCode()).isEqualTo("TM01");
        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR1001");
        assertThat(response.insuranceCompanyType()).isEqualTo("생보");
        assertThat(response.productType()).isEqualTo("보장성");
        assertThat(response.paymentStart()).isEqualTo(1);
        assertThat(response.paymentEnd()).isEqualTo(36);
        assertThat(response.paymentCycle()).isEqualTo("월납");
        assertThat(response.productCode()).isEqualTo("P001");
        assertThat(response.productName()).isEqualTo("상품명");
        assertThat(response.paymentBasis()).isEqualTo("보험료");
        assertThat(response.commissionPosition()).isEqualTo("FC");
        assertThat(response.startDate()).isEqualTo("20260101");
        assertThat(response.totalPaymentRate()).isEqualTo(new BigDecimal("100.000"));
        assertThat(response.payRate01()).isEqualTo(new BigDecimal("1.001"));
        assertThat(response.payRate60()).isEqualTo(new BigDecimal("60.060"));
        assertThat(response.category()).isEqualTo("현재");
        assertThat(response.endType()).isEqualTo("N");
        assertThat(response.ruleNumber()).isEqualTo("RULE-1");
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31T10:20:30");
    }

    @Test
    void serializesRateColumnsAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(EmployeePayRateStandardRowResponse.fromEntity(sampleEntity()));

        assertThat(json.get("seq").asInt()).isEqualTo(7);
        assertThat(json.get("insuranceCompanyCode").asText()).isEqualTo("ISR1001");
        assertThat(json.get("payRate01").decimalValue().toPlainString()).isEqualTo("1.001");
        assertThat(new BigDecimal("60.060").compareTo(json.get("payRate60").decimalValue())).isEqualTo(0);
        assertThat(json.get("systemDate").asText()).isEqualTo("2026-01-31T10:20:30");
    }

    private static PayMaintenanceRegulationStdEmployee sampleEntity() {
        return PayMaintenanceRegulationStdEmployee.builder()
                .seq(7)
                .headquartersCode("HQ01")
                .branchCode("BR01")
                .subBranchCode("SB01")
                .teamCode("TM01")
                .employeeCode("M0001")
                .insuranceCompanyCode("ISR1001")
                .insuranceCompanyType("생보")
                .productType("보장성")
                .paymentStart(1)
                .paymentEnd(36)
                .paymentCycle("월납")
                .productCode("P001")
                .productName("상품명")
                .paymentBasis("보험료")
                .commissionPosition("FC")
                .paymentLimitDate("20261231")
                .startDate("20260101")
                .endDate("20261231")
                .totalInstallments(36)
                .totalPaymentRate(new BigDecimal("100.000"))
                .advancePaymentMonth(0)
                .overdueRate(new BigDecimal("0.100"))
                .collectionTransferRate(new BigDecimal("0.200"))
                .insuranceGuarantee("Y")
                .firstPaymentBasis("초회")
                .adjustmentRateBasis("기본")
                .insurerRuleApplyYn("N")
                .accumulationRate(5)
                .payRate01(new BigDecimal("1.001"))
                .payRate60(new BigDecimal("60.060"))
                .category("현재")
                .endType("N")
                .ruleNumber("RULE-1")
                .registrar("M9999")
                .systemDate(LocalDateTime.of(2026, 1, 31, 10, 20, 30))
                .build();
    }
}
