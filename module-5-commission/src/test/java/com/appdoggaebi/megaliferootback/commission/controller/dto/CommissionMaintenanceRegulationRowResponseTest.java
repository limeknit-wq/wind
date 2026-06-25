package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayMaintenanceRegulation;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;

class CommissionMaintenanceRegulationRowResponseTest {

    @Test
    void mapsEntityFieldsAndEnrichedNamesToResponse() {
        CommissionMaintenanceRegulationRowResponse response = CommissionMaintenanceRegulationRowResponse.fromEntity(
                entity(),
                "서울본부",
                "강남지사",
                "서초지점",
                "메가보험",
                "등록자"
        );

        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.headquartersCode()).isEqualTo("H001");
        assertThat(response.headquartersName()).isEqualTo("서울본부");
        assertThat(response.branchCode()).isEqualTo("B001");
        assertThat(response.branchName()).isEqualTo("강남지사");
        assertThat(response.subBranchCode()).isEqualTo("S001");
        assertThat(response.subBranchName()).isEqualTo("서초지점");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.insuranceCompanyName()).isEqualTo("메가보험");
        assertThat(response.insuranceCompanyType()).isEqualTo("생보");
        assertThat(response.productType()).isEqualTo("장기");
        assertThat(response.paymentStart()).isEqualTo(1);
        assertThat(response.paymentEnd()).isEqualTo(36);
        assertThat(response.paymentCycle()).isEqualTo("월납");
        assertThat(response.productCode()).isEqualTo("P001");
        assertThat(response.productName()).isEqualTo("상품A");
        assertThat(response.paymentBasis()).isEqualTo("보험료");
        assertThat(response.commissionPosition()).isEqualTo("FC");
        assertThat(response.startDate()).isEqualTo("20240101");
        assertThat(response.endDate()).isEqualTo("99991231");
        assertThat(response.totalInstallments()).isEqualTo(36);
        assertThat(response.totalPaymentRate()).isEqualTo(new BigDecimal("120.000"));
        assertThat(response.firstCommissionRate()).isEqualTo(new BigDecimal("3.000"));
        assertThat(response.payRate01()).isEqualTo(new BigDecimal("1.100"));
        assertThat(response.payRate36()).isEqualTo(new BigDecimal("36.360"));
        assertThat(response.category()).isEqualTo("정상");
        assertThat(response.endType()).isEqualTo("N");
        assertThat(response.registrar()).isEqualTo("admin");
        assertThat(response.registrarName()).isEqualTo("등록자");
    }

    @Test
    void serializesRatesAsJsonNumbers() {
        CommissionMaintenanceRegulationRowResponse response = CommissionMaintenanceRegulationRowResponse.fromEntity(
                entity(),
                "서울본부",
                "강남지사",
                "서초지점",
                "메가보험",
                "등록자"
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("totalPaymentRate").isNumber()).isTrue();
        assertThat(json.get("payRate01").isNumber()).isTrue();
        assertThat(json.get("payRate36").isNumber()).isTrue();
    }

    private static PayMaintenanceRegulation entity() {
        return PayMaintenanceRegulation.builder()
                .seq(10)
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
                .commissionPosition("FC")
                .startDate("20240101")
                .endDate("99991231")
                .totalInstallments(36)
                .totalPaymentRate(new BigDecimal("120.000"))
                .advancePaymentMonth(1)
                .overdueRate(new BigDecimal("0.100"))
                .collectionTransferRate(new BigDecimal("0.200"))
                .insuranceGuarantee("Y")
                .firstCommissionRate(new BigDecimal("3.000"))
                .firstPaymentBasis("초회")
                .payRate01(new BigDecimal("1.100"))
                .payRate36(new BigDecimal("36.360"))
                .category("정상")
                .endType("N")
                .registrar("admin")
                .build();
    }
}
