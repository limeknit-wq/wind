package com.appdoggaebi.megaliferootback.commission.controller.dto;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.util.Set;
import java.util.stream.Collectors;

class OvFlatRateRuleSaveRequestTest {

    @Test
    void readsKoreanJsonKeysAndPassesValidationForEntityRequiredFields() throws Exception {
        OvFlatRateRuleSaveRequest request = DtoTestSupport.readValue("""
                {
                  "규정단위": "개인",
                  "지점코드": "S0001",
                  "FC코드": "FC001",
                  "증권번호": "POL001",
                  "조직명": "강남사업단",
                  "FC명": "홍길동",
                  "보종": "장기",
                  "보험사코드": "ISR101",
                  "적용구분": "신계약",
                  "시작일": "20260101",
                  "종료일": "99991231",
                  "OV비율": 12.3456,
                  "OV기준": "FC지급액",
                  "OV산출방식": "정률",
                  "OV수령자코드": "FC999",
                  "OV수령자직책": "팀장",
                  "OV수령자명": "김관리",
                  "비고": "테스트",
                  "사용여부": "Y",
                  "규정타입": "OV",
                  "등록자": "admin"
                }
                """, OvFlatRateRuleSaveRequest.class);

        assertThat(request.ruleUnit()).isEqualTo("개인");
        assertThat(request.storeCode()).isEqualTo("S0001");
        assertThat(request.fcCode()).isEqualTo("FC001");
        assertThat(request.ovRate()).isEqualTo(new BigDecimal("12.3456"));
        assertThat(request.ovBasis()).isEqualTo("FC지급액");
        assertThat(request.ovCalcMethod()).isEqualTo("정률");
        assertThat(DtoTestSupport.validator().validate(request).isEmpty()).isTrue();
    }

    @Test
    void rejectsMissingEntityRequiredFields() {
        OvFlatRateRuleSaveRequest request = new OvFlatRateRuleSaveRequest(
                null,
                null,
                "FC001",
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                "",
                null,
                "",
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                null
        );

        Set<String> violatedFields = DtoTestSupport.validator().validate(request).stream()
                .map(violation -> violation.getPropertyPath().toString())
                .collect(Collectors.toSet());

        assertThat(violatedFields)
                .containsExactlyInAnyOrder("startDate", "endDate", "ovRate", "ovBasis", "ovCalcMethod");
    }
}
