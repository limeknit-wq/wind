package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;

class CommissionPaymentDetailRawRowResponseTest {

    @Test
    void mapsEntityFieldsAndEnrichedNames() {
        CommissionPaymentDetailRawRowResponse response = response();

        assertThat(response.performanceMonth()).isEqualTo("202601");
        assertThat(response.paymentMonth()).isEqualTo("202602");
        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.headquartersCode()).isEqualTo("HQ01");
        assertThat(response.headquartersName()).isEqualTo("사업단명");
        assertThat(response.branchCode()).isEqualTo("BR01");
        assertThat(response.branchName()).isEqualTo("본부명");
        assertThat(response.subBranchCode()).isEqualTo("SB01");
        assertThat(response.subBranchName()).isEqualTo("지점명");
        assertThat(response.centerCode()).isEqualTo("CT01");
        assertThat(response.centerName()).isEqualTo("센터명");
        assertThat(response.teamCode()).isEqualTo("TM01");
        assertThat(response.teamName()).isEqualTo("팀명");
        assertThat(response.partnerCompany()).isEqualTo("보험사명");
        assertThat(response.commissionName()).isEqualTo("모집수수료");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.productName()).isEqualTo("테스트상품");
        assertThat(response.installment()).isEqualTo(3);
        assertThat(response.collectionEmployeeCode()).isEqualTo("M0002");
        assertThat(response.collectionEmployeeName()).isEqualTo("수금사원명");
        assertThat(response.commissionType()).isEqualTo("FC");
        assertThat(response.paymentType()).isEqualTo("수금");
        assertThat(response.paidPremium()).isEqualTo(100000L);
        assertThat(response.convertedPremium()).isEqualTo(80000L);
        assertThat(response.paymentRate()).isEqualByComparingTo(new BigDecimal("12.345"));
        assertThat(response.paymentAmount()).isEqualTo(12345L);
        assertThat(response.contractDate()).isEqualTo("20260115");
        assertThat(response.contractStatus()).isEqualTo("정상");
        assertThat(response.productCategory()).isEqualTo("보장성");
        assertThat(response.paymentMethod()).isEqualTo("월납");
        assertThat(response.contractor()).isEqualTo("계약자");
    }

    @Test
    void serializesPremiumRateAndAmountAsJsonNumbers() {
        CommissionPaymentDetailRawRowResponse response = response();
        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("paidPremium").isNumber()).isTrue();
        assertThat(json.get("paidPremium").asLong()).isEqualTo(100000L);
        assertThat(json.get("convertedPremium").isNumber()).isTrue();
        assertThat(json.get("convertedPremium").asLong()).isEqualTo(80000L);
        assertThat(json.get("paymentRate").isNumber()).isTrue();
        assertThat(json.get("paymentRate").decimalValue()).isEqualByComparingTo(new BigDecimal("12.345"));
        assertThat(json.get("paymentAmount").isNumber()).isTrue();
        assertThat(json.get("paymentAmount").asLong()).isEqualTo(12345L);
    }

    private static CommissionPaymentDetailRawRowResponse response() {
        return CommissionPaymentDetailRawRowResponse.fromEntity(
                entity(),
                "202602",
                "홍길동",
                "사업단명",
                "본부명",
                "지점명",
                "센터명",
                "팀명",
                "보험사명",
                "수금사원명",
                "모집수수료"
        );
    }

    private static CommissionDetailEmployee entity() {
        return CommissionDetailEmployee.builder()
                .performanceMonth("202601")
                .employeeCode("M0001")
                .headquartersCode("HQ01")
                .branchCode("BR01")
                .subBranchCode("SB01")
                .centerCode("CT01")
                .teamCode("TM01")
                .commissionName("초회수수료")
                .partnerCompany("ISR1001")
                .policyNumber("POL123")
                .installment(3)
                .commissionType("FC")
                .paymentType("수금")
                .commissionAggregationType("정산")
                .collectionEmployeeCode("M0002")
                .productCategory("보장성")
                .paymentMethod("월납")
                .productName("테스트상품")
                .paidPremium(100000L)
                .convertedPremium(80000L)
                .paymentRate(new BigDecimal("12.345"))
                .paymentAmount(12345L)
                .contractor("계약자")
                .contractDate("20260115")
                .contractStatus("정상")
                .build();
    }
}
