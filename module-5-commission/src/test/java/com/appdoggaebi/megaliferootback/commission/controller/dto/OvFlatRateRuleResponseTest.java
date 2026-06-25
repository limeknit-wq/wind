package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

class OvFlatRateRuleResponseTest {

    @Test
    void mapsLegacyJdbcColumnNamesToResponseFields() {
        OvFlatRateRuleResponse response = OvFlatRateRuleResponse.fromLegacyRow(legacyRow());

        assertThat(response.seq()).isEqualTo(10);
        assertThat(response.ruleUnit()).isEqualTo("지점");
        assertThat(response.storeCode()).isEqualTo("S001");
        assertThat(response.fcCode()).isEqualTo("FC001");
        assertThat(response.policyNumber()).isEqualTo("POL-001");
        assertThat(response.orgName()).isEqualTo("서울조직");
        assertThat(response.fcName()).isEqualTo("홍길동");
        assertThat(response.productCategory()).isEqualTo("장기");
        assertThat(response.insuranceCompanyCode()).isEqualTo("ISR101");
        assertThat(response.applyType()).isEqualTo("전체");
        assertThat(response.startDate()).isEqualTo("20240101");
        assertThat(response.endDate()).isEqualTo("99991231");
        assertThat(response.ovRate()).isEqualTo(new BigDecimal("7.5000"));
        assertThat(response.ovBasis()).isEqualTo("FC지급액");
        assertThat(response.ovCalcMethod()).isEqualTo("정률");
        assertThat(response.ovRecipientCode()).isEqualTo("OV001");
        assertThat(response.ovRecipientPosition()).isEqualTo("팀장");
        assertThat(response.ovRecipientName()).isEqualTo("김팀장");
        assertThat(response.remarks()).isEqualTo("비고");
        assertThat(response.useYn()).isEqualTo("Y");
        assertThat(response.ruleType()).isEqualTo("기본");
        assertThat(response.registrar()).isEqualTo("admin");
        assertThat(response.registerDate()).isEqualTo("2024-01-02T03:04:05");
        assertThat(response.modifyDate()).isEqualTo("2024-02-03T04:05:06");
    }

    @Test
    void serializesRateAsJsonNumber() {
        OvFlatRateRuleResponse response = OvFlatRateRuleResponse.fromLegacyRow(legacyRow());

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("ovRate").isNumber()).isTrue();
    }

    @Test
    void rejectsMissingRequiredColumn() {
        Map<String, Object> row = legacyRow();
        row.remove("OV비율");

        assertThatThrownBy(() -> OvFlatRateRuleResponse.fromLegacyRow(row))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Missing OV flat-rate rule field: OV비율");
    }

    private static Map<String, Object> legacyRow() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("SEQ", 10);
        row.put("규정단위", "지점");
        row.put("지점코드", "S001");
        row.put("FC코드", "FC001");
        row.put("증권번호", "POL-001");
        row.put("조직명", "서울조직");
        row.put("FC명", "홍길동");
        row.put("보종", "장기");
        row.put("보험사코드", "ISR101");
        row.put("적용구분", "전체");
        row.put("시작일", "20240101");
        row.put("종료일", "99991231");
        row.put("OV비율", new BigDecimal("7.5000"));
        row.put("OV기준", "FC지급액");
        row.put("OV산출방식", "정률");
        row.put("OV수령자코드", "OV001");
        row.put("OV수령자직책", "팀장");
        row.put("OV수령자명", "김팀장");
        row.put("비고", "비고");
        row.put("사용여부", "Y");
        row.put("규정타입", "기본");
        row.put("등록자", "admin");
        row.put("등록일자", LocalDateTime.of(2024, 1, 2, 3, 4, 5));
        row.put("수정일자", "2024-02-03T04:05:06");
        return row;
    }
}
