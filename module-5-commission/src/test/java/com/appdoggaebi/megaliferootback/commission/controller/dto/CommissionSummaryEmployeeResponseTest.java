package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

class CommissionSummaryEmployeeResponseTest {

    @Test
    void mapsSummaryTestRowFromEntityColumnsAndFrontendFields() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("업적년월", "202601");
        row.put("사원코드", "M0001");
        row.put("사원명", "홍길동");
        row.put("재직구분", "001");
        row.put("본부코드", "HQ01");
        row.put("지사코드", "BR01");
        row.put("지점코드", "SB01");
        row.put("센터코드", "CT01");
        row.put("팀코드", "TM01");
        row.put("지급구분", "정상");
        row.put("신계약건수", 2);
        row.put("신계약보험료", BigDecimal.valueOf(300000));
        row.put("유지계약건수", 4);
        row.put("유지계약보험료", 500000L);
        row.put("해약건수", 1);
        row.put("지급수수료", 10000L);
        row.put("환수수수료", 2000L);
        row.put("기타지급공제세전건수", 3L);
        row.put("기타지급세전", 4000L);
        row.put("기타공제세전", 500L);
        row.put("기타지급세전물품", 600L);
        row.put("세전지급액", 11500L);
        row.put("소득세", 700L);
        row.put("주민세", 70L);
        row.put("부가세", 0L);
        row.put("세후지급액", 10730L);
        row.put("기타지급공제세후건수", 1L);
        row.put("기타지급세후", 300L);
        row.put("기타공제세후", 100L);
        row.put("지급보류액", 0L);
        row.put("보류지급액", 0L);
        row.put("실지급액", 10930L);
        row.put("전월미환수잔액", 1000L);
        row.put("당월환수금액", 200L);
        row.put("당월미환수잔액", 800L);
        row.put("등록자", "M9999");
        row.put("비고", "검증");
        row.put("시스템일자", Timestamp.valueOf(LocalDateTime.of(2026, 1, 31, 10, 20, 30)));

        CommissionSummaryEmployeeResponse response = CommissionSummaryEmployeeResponse.fromSummaryTestRow(row, "재직");

        assertThat(response.performanceMonth()).isEqualTo("202601");
        assertThat(response.employeeCode()).isEqualTo("M0001");
        assertThat(response.employeeName()).isEqualTo("홍길동");
        assertThat(response.employmentStatus()).isEqualTo("재직");
        assertThat(response.headquartersCode()).isEqualTo("HQ01");
        assertThat(response.newContractCount()).isEqualTo(2);
        assertThat(response.newContractPremium()).isEqualTo(300000L);
        assertThat(response.otherPaymentPreTax()).isEqualTo(4000L);
        assertThat(response.otherDeductionPreTax()).isEqualTo(500L);
        assertThat(response.vatTax()).isEqualTo(0L);
        assertThat(response.registrar()).isEqualTo("M9999");
        assertThat(response.remarks()).isEqualTo("검증");
        assertThat(response.systemDate()).isEqualTo("2026-01-31 10:20:30.0");
    }

    @Test
    void serializesFrontendSummaryFields() {
        CommissionSummaryEmployeeResponse response = new CommissionSummaryEmployeeResponse(
                "202601",
                "M0001",
                "홍길동",
                "재직",
                "HQ01",
                "BR01",
                "SB01",
                "CT01",
                "TM01",
                "정상",
                2,
                300000L,
                4,
                500000L,
                1,
                10000L,
                2000L,
                3L,
                4000L,
                500L,
                600L,
                11500L,
                700L,
                70L,
                0L,
                10730L,
                1L,
                300L,
                100L,
                0L,
                0L,
                10930L,
                1000L,
                200L,
                800L,
                "M9999",
                "검증",
                "2026-01-31 10:20:30.0"
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("performanceMonth").asText()).isEqualTo("202601");
        assertThat(json.get("employeeCode").asText()).isEqualTo("M0001");
        assertThat(json.get("otherPaymentPreTax").asLong()).isEqualTo(4000L);
        assertThat(json.get("otherDeductionPreTax").asLong()).isEqualTo(500L);
        assertThat(json.get("vatTax").asLong()).isEqualTo(0L);
        assertThat(json.get("registrar").asText()).isEqualTo("M9999");
        assertThat(json.get("systemDate").asText()).isEqualTo("2026-01-31 10:20:30.0");
    }
}
