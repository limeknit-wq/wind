package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.MaintenanceCommissionRule2;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDateTime;

class CommissionStandardRuleResponseTest {

    @Test
    void mapsEntityFieldsToResponse() {
        CommissionStandardRuleResponse response = CommissionStandardRuleResponse.fromEntity(entity());

        assertThat(response.headquartersCode()).isEqualTo("H001");
        assertThat(response.branchCode()).isEqualTo("B001");
        assertThat(response.subBranchCode()).isEqualTo("S001");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.insuranceCompanyType()).isEqualTo("생보");
        assertThat(response.productType()).isEqualTo("장기");
        assertThat(response.paymentStart()).isEqualTo(1);
        assertThat(response.paymentEnd()).isEqualTo(36);
        assertThat(response.paymentCycle()).isEqualTo("월납");
        assertThat(response.productCode()).isEqualTo("P001");
        assertThat(response.productName()).isEqualTo("상품A");
        assertThat(response.paymentBasis()).isEqualTo("보험료");
        assertThat(response.startDate()).isEqualTo("20240101");
        assertThat(response.endDate()).isEqualTo("99991231");
        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.totalPaymentInstallment()).isEqualTo(36);
        assertThat(response.totalPaymentRate()).isEqualTo(new BigDecimal("120.000"));
        assertThat(response.paymentRate01()).isEqualTo(new BigDecimal("1.100"));
        assertThat(response.paymentRate36()).isEqualTo(new BigDecimal("36.360"));
        assertThat(response.endType()).isEqualTo("N");
        assertThat(response.registrar()).isEqualTo("admin");
        assertThat(response.systemDate()).isEqualTo("2024-01-02T03:04:05");
    }

    @Test
    void serializesRatesAsJsonNumbers() {
        CommissionStandardRuleResponse response = CommissionStandardRuleResponse.fromEntity(entity());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("totalPaymentRate").isNumber()).isTrue();
        assertThat(json.get("paymentRate01").isNumber()).isTrue();
        assertThat(json.get("paymentRate36").isNumber()).isTrue();
    }

    private static MaintenanceCommissionRule2 entity() {
        return MaintenanceCommissionRule2.builder()
                .headquartersCode("H001")
                .branchCode("B001")
                .subBranchCode("S001")
                .insuranceCompanyCode("ISR101")
                .insuranceCompanyType("생보")
                .productType("장기")
                .paymentStart(1)
                .paymentEnd(36)
                .paymentCycle("월납")
                .productCode("P001")
                .productName("상품A")
                .paymentBasis("보험료")
                .startDate("20240101")
                .endDate("99991231")
                .seq(10)
                .totalPaymentInstallment(36)
                .totalPaymentRate(new BigDecimal("120.000"))
                .advancePaymentMonth(1)
                .overdue(new BigDecimal("0.100"))
                .collectionTransfer(new BigDecimal("0.200"))
                .insuranceGuarantee("Y")
                .firstCommissionRate(new BigDecimal("3.000"))
                .firstPaymentBasis("초회")
                .paymentRate01(new BigDecimal("1.100"))
                .paymentRate36(new BigDecimal("36.360"))
                .endType("N")
                .registrar("admin")
                .systemDate(LocalDateTime.of(2024, 1, 2, 3, 4, 5))
                .build();
    }
}
