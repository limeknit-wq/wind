package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import java.util.LinkedHashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class CommissionPaymentListRowResponseTest {

    @Test
    void mapsPolicyCommissionEntityBackedRow() {
        CommissionPaymentListRowResponse response = CommissionPaymentListRowResponse.fromLegacyRow(
                policyCommissionRow(entity())
        );

        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.headquartersName()).isEqualTo("사업단명");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.productInsuranceType()).isEqualTo("장기");
        assertThat(response.productName()).isEqualTo("상품명");
        assertThat(response.contractDate()).isEqualTo("20260115");
        assertThat(response.partnerCompanyName()).isEqualTo("보험사명");
        assertThat(response.contractor()).isEqualTo("계약자");
        assertThat(response.paymentMethod()).isEqualTo("월납");
        assertThat(response.installment()).isEqualTo(3);
        assertThat(response.productCategory()).isEqualTo("정상");
        assertThat(response.detailType()).isEqualTo("초회");
        assertThat(response.paidPremium()).isEqualTo(100000L);
        assertThat(response.convertedPremium()).isEqualTo(80000L);
        assertThat(response.recruitCommission()).isEqualTo(1000L);
        assertThat(response.maintenanceCommission()).isEqualTo(2000L);
        assertThat(response.refundCommission()).isEqualTo(-300L);
        assertThat(response.otherCommission()).isEqualTo(400L);
        assertThat(response.totalCommission()).isEqualTo(3100L);
        assertThat(response.partnerType()).isEqualTo("생보");
        assertThat(response.insuranceType()).isEqualTo("보종");
        assertThat(response.collectionEmployeeCode()).isEqualTo("C0001");
        assertThat(response.collectionEmployeeName()).isEqualTo("수금사원");
    }

    @Test
    void serializesNumericFieldsAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(CommissionPaymentListRowResponse.fromLegacyRow(
                policyCommissionRow(entity())
        ));

        assertThat(json.get("installment").isNumber()).isTrue();
        assertThat(json.get("paidPremium").isNumber()).isTrue();
        assertThat(json.get("convertedPremium").isNumber()).isTrue();
        assertThat(json.get("totalCommission").asLong()).isEqualTo(3100L);
        assertThat(json.get("autoProportional").asLong()).isEqualTo(600L);
        assertThat(json.get("autoPerformance").asLong()).isEqualTo(700L);
    }

    @Test
    void omitsNullFieldsForExceptionUnionRows() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("employeeCode", "M0002");
        row.put("employeeName", "예외사원");
        row.put("policyNumber", "POL999");
        row.put("productCategory", "예외");
        row.put("detailType", "기타지급");
        row.put("partnerCompanyName", "보험사명");
        row.put("recruitCommission", 5000L);
        row.put("refundCommission", -1000L);
        row.put("totalCommission", 4000L);
        row.put("totalExcludeOA", 4000L);
        row.put("partnerType", "");

        JsonNode json = DtoTestSupport.tree(CommissionPaymentListRowResponse.fromLegacyRow(row));

        assertThat(json.get("employeeCode").asText()).isEqualTo("M0002");
        assertThat(json.get("productCategory").asText()).isEqualTo("예외");
        assertThat(json.get("totalCommission").asLong()).isEqualTo(4000L);
        assertThat(json.has("productInsuranceType")).isFalse();
        assertThat(json.has("paidPremium")).isFalse();
        assertThat(json.has("collectionEmployeeCode")).isFalse();
    }

    private static PayPolicyNumberCommission entity() {
        return PayPolicyNumberCommission.builder()
                .employeeCode("M0001")
                .policyNumber("POL123")
                .productType("장기")
                .productName("상품명")
                .contractDate("20260115")
                .partnerCompany("ISR1001")
                .contractorName("계약자")
                .paymentMethod("월납")
                .paymentInstallment(3)
                .category("정상")
                .vehicleNumber("12가3456")
                .detailType("초회")
                .lastPaymentDate("20260131")
                .status("정상")
                .premium(100000L)
                .convertedPremium(80000L)
                .oaConversion(9000L)
                .firstCommission(1000L)
                .maintenanceCommission(2000L)
                .refundCommission(-300L)
                .otherCommission(400L)
                .collectionCommission(500L)
                .autoProportionalCommission(600L)
                .autoPerformanceCommission(700L)
                .insuranceType("보종")
                .collectionEmployeeCode("C0001")
                .build();
    }

    private static Map<String, Object> policyCommissionRow(PayPolicyNumberCommission entity) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("employeeCode", entity.getEmployeeCode());
        row.put("employeeName", "홍길동");
        row.put("headquartersName", "사업단명");
        row.put("branchName", "본부명");
        row.put("subBranchName", "지점명");
        row.put("centerName", "센터명");
        row.put("teamName", "팀명");
        row.put("policyNumber", entity.getPolicyNumber());
        row.put("productInsuranceType", entity.getProductType());
        row.put("productName", entity.getProductName());
        row.put("contractDate", entity.getContractDate());
        row.put("partnerCompanyName", "보험사명");
        row.put("contractor", entity.getContractorName());
        row.put("paymentMethod", entity.getPaymentMethod());
        row.put("installment", entity.getPaymentInstallment());
        row.put("productCategory", entity.getCategory());
        row.put("vehicleNumber", entity.getVehicleNumber());
        row.put("detailType", entity.getDetailType());
        row.put("lastPaymentDate", entity.getLastPaymentDate());
        row.put("contractStatus", entity.getStatus());
        row.put("paidPremium", entity.getPremium());
        row.put("convertedPremium", entity.getConvertedPremium());
        row.put("oaConversion", entity.getOaConversion());
        row.put("recruitCommission", entity.getFirstCommission());
        row.put("oaCommission", 0L);
        row.put("maintenanceCommission", entity.getMaintenanceCommission());
        row.put("refundCommission", entity.getRefundCommission());
        row.put("otherCommission", entity.getOtherCommission());
        row.put("totalCommission", 3100L);
        row.put("totalExcludeOA", 3100L);
        row.put("collectionCommission", entity.getCollectionCommission());
        row.put("autoProportional", entity.getAutoProportionalCommission());
        row.put("autoPerformance", entity.getAutoPerformanceCommission());
        row.put("partnerType", "생보");
        row.put("insuranceType", entity.getInsuranceType());
        row.put("collectionEmployeeCode", entity.getCollectionEmployeeCode());
        row.put("collectionEmployeeName", "수금사원");
        row.put("collectionHeadquartersName", "수금사업단");
        row.put("collectionBranchName", "수금본부");
        row.put("collectionSubBranchName", "수금지점");
        row.put("collectionCenterName", "수금센터");
        row.put("collectionTeamName", "수금팀");
        return row;
    }
}
