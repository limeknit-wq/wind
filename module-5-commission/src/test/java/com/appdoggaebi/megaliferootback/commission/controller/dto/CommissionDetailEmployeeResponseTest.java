package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionDetailEmployeeResponseTest {

    @Test
    void mapsDetailTestRowFromEntityColumns() {
        CommissionDetailEmployeeResponse response = CommissionDetailEmployeeResponse.fromDetailTestRow(sampleRow());

        assertThat(response.performanceMonth()).isEqualTo("202601");
        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.headquartersCode()).isEqualTo("HQ01");
        assertThat(response.commissionName()).isEqualTo("초회수수료");
        assertThat(response.partnerCompany()).isEqualTo("ISR1001");
        assertThat(response.policyNumber()).isEqualTo("POL123");
        assertThat(response.installment()).isEqualTo(1);
        assertThat(response.commissionType()).isEqualTo("FC");
        assertThat(response.paymentType()).isEqualTo("수금");
        assertThat(response.commissionAggregationType()).isEqualTo("정산");
        assertThat(response.collectionEmployeeCode()).isEqualTo("M0002");
        assertThat(response.paidPremium()).isEqualTo(100000L);
        assertThat(response.convertedPremium()).isEqualTo(80000L);
        assertThat(response.paymentRate()).isEqualTo(new BigDecimal("12.345"));
        assertThat(response.paymentAmount()).isEqualTo(12345L);
        assertThat(response.contractor()).isEqualTo("계약자");
        assertThat(response.productInsuranceType()).isEqualTo("생보");
        assertThat(response.settlementMonthPremium()).isEqualTo(70000L);
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.systemDate()).isEqualTo("2026-01-31 10:20:30.0");
        assertThat(response.basePaymentRate()).isEqualTo(new BigDecimal("10.000"));
        assertThat(response.excelRemarks()).isEqualTo("엑셀검증");
    }

    @Test
    void serializesTypedDetailFields() {
        JsonNode json = DtoTestSupport.tree(CommissionDetailEmployeeResponse.fromDetailTestRow(sampleRow()));

        assertThat(json.get("performanceMonth").asText()).isEqualTo("202601");
        assertThat(json.get("employeeCode").asText()).isEqualTo("M0001");
        assertThat(json.get("policyNumber").asText()).isEqualTo("POL123");
        assertThat(json.get("installment").asInt()).isEqualTo(1);
        assertThat(json.get("paymentAmount").asLong()).isEqualTo(12345L);
        assertThat(json.get("paymentRate").decimalValue().toPlainString()).isEqualTo("12.345");
        assertThat(json.get("registrar").asText()).isEqualTo("M9999");
        assertThat(json.get("systemDate").asText()).isEqualTo("2026-01-31 10:20:30.0");
    }

    @Test
    void failsWhenEntityAliasIsMissing() {
        Map<String, Object> row = sampleRow();
        row.remove("엑셀비고");

        assertThatThrownBy(() -> CommissionDetailEmployeeResponse.fromDetailTestRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing required column alias: 엑셀비고");
    }

    private static Map<String, Object> sampleRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("업적년월", "202601");
        row.put("사원코드", "M0001");
        row.put("본부코드", "HQ01");
        row.put("지사코드", "BR01");
        row.put("지점코드", "SB01");
        row.put("센터코드", "CT01");
        row.put("팀코드", "TM01");
        row.put("수수료명", "초회수수료");
        row.put("제휴사", "ISR1001");
        row.put("증권번호", "POL123");
        row.put("회차", 1);
        row.put("수수료구분", "FC");
        row.put("지급구분", "수금");
        row.put("수수료집계구분", "정산");
        row.put("수금사원코드", "M0002");
        row.put("상품종류", "보장성");
        row.put("납입방법", "월납");
        row.put("상품명", "테스트상품");
        row.put("납입보험료", BigDecimal.valueOf(100000));
        row.put("환산보험료", 80000L);
        row.put("지급율", new BigDecimal("12.345"));
        row.put("지급액", 12345L);
        row.put("기지급일", "20260225");
        row.put("마감구분", "마감");
        row.put("수수료구분명", "초회");
        row.put("계약자", "계약자");
        row.put("계약일자", "20260115");
        row.put("상품보종", "생보");
        row.put("정산월초", 70000L);
        row.put("적립구분", "일반");
        row.put("등록자", "M9999");
        row.put("비고", "검증");
        row.put("시스템일자", Timestamp.valueOf(LocalDateTime.of(2026, 1, 31, 10, 20, 30)));
        row.put("계약상태", "정상");
        row.put("기본지급율", new BigDecimal("10.000"));
        row.put("엑셀비고", "엑셀검증");
        return row;
    }
}
