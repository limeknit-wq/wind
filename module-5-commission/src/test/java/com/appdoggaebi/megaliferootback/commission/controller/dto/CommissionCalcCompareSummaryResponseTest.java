package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

class CommissionCalcCompareSummaryResponseTest {

    @Test
    void mapsLegacySummaryAndDiffRowsToResponse() {
        CommissionCalcCompareSummaryResponse response =
                CommissionCalcCompareSummaryResponse.fromLegacy(legacyResult());

        assertThat(response.newCount()).isEqualTo(10);
        assertThat(response.legacyCount()).isEqualTo(9);
        assertThat(response.newFcTotal()).isEqualTo(100000L);
        assertThat(response.newFcEmpCnt()).isEqualTo(8);
        assertThat(response.legacyFcTotal()).isEqualTo(90000L);
        assertThat(response.legacyFcEmpCnt()).isEqualTo(7);
        assertThat(response.newOvTotal()).isEqualTo(30000L);
        assertThat(response.newOvCount()).isEqualTo(4);
        assertThat(response.legacyOvTotal()).isEqualTo(20000L);
        assertThat(response.legacyOvCount()).isEqualTo(3);
        assertThat(response.fcDiffCount()).isEqualTo(1);
        assertThat(response.fcDiffs().get(0).employeeCode()).isEqualTo("E001");
        assertThat(response.fcDiffs().get(0).employeeName()).isEqualTo("홍길동");
        assertThat(response.fcDiffs().get(0).difference()).isEqualTo(1000L);
        assertThat(response.ovDiffCount()).isEqualTo(1);
        assertThat(response.ovDiffs().get(0).countDifference()).isEqualTo(1L);
        assertThat(response.ovDiffs().get(0).amountDifference()).isEqualTo(10000L);
        assertThat(response.newSummaryCount()).isEqualTo(2);
        assertThat(response.legacySummaryCount()).isEqualTo(1);
        assertThat(response.summaryDiffCount()).isEqualTo(1);
        assertThat(response.summaryDiffs().get(0).existenceType()).isEqualTo("양쪽");
    }

    @Test
    void serializesNestedDiffAmountsAsJsonNumbers() {
        JsonNode json = DtoTestSupport.tree(CommissionCalcCompareSummaryResponse.fromLegacy(legacyResult()));

        assertThat(json.get("newFcTotal").isNumber()).isTrue();
        assertThat(json.get("fcDiffs").get(0).get("newFc").isNumber()).isTrue();
        assertThat(json.get("ovDiffs").get(0).get("amountDifference").isNumber()).isTrue();
        assertThat(json.get("summaryDiffs").get(0).get("organization").asText()).isEqualTo("조직A");
    }

    private static Map<String, Object> legacyResult() {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("newCount", 10);
        result.put("legacyCount", 9);
        result.put("newFcTotal", 100000);
        result.put("newFcEmpCnt", 8);
        result.put("legacyFcTotal", 90000L);
        result.put("legacyFcEmpCnt", 7L);
        result.put("newOvTotal", 30000);
        result.put("newOvCount", 4L);
        result.put("legacyOvTotal", 20000L);
        result.put("legacyOvCount", 3);
        result.put("fcDiffCount", 1);
        result.put("fcDiffs", List.of(fcDiff()));
        result.put("ovDiffCount", 1);
        result.put("ovDiffs", List.of(ovDiff()));
        result.put("newSummaryCount", 2);
        result.put("legacySummaryCount", 1);
        result.put("summaryDiffCount", 1);
        result.put("summaryDiffs", List.of(summaryDiff()));
        return result;
    }

    private static Map<String, Object> fcDiff() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원코드", "E001");
        row.put("사원명", "홍길동");
        row.put("조직", "조직A");
        row.put("신규FC", 5000);
        row.put("기존FC", 4000);
        row.put("차이", 1000);
        return row;
    }

    private static Map<String, Object> ovDiff() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원코드", "E001");
        row.put("사원명", "홍길동");
        row.put("조직", "조직A");
        row.put("신규건수", 2);
        row.put("기존건수", 1);
        row.put("건수차이", 1);
        row.put("신규OV", 30000);
        row.put("기존OV", 20000);
        row.put("금액차이", 10000);
        return row;
    }

    private static Map<String, Object> summaryDiff() {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사원코드", "E001");
        row.put("사원명", "홍길동");
        row.put("조직", "조직A");
        row.put("신규실지급액", 70000);
        row.put("기존실지급액", 65000);
        row.put("실지급액차이", 5000);
        row.put("신규지급수수료", 80000);
        row.put("기존지급수수료", 72000);
        row.put("지급수수료차이", 8000);
        row.put("신규환수수수료", 10000);
        row.put("기존환수수수료", 7000);
        row.put("환수수수료차이", 3000);
        row.put("존재구분", "양쪽");
        return row;
    }
}
