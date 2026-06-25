package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse.AmountRow;
import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse.EmployeeInfo;
import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse.FcCommissionRow;
import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse.FinalCalc;
import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse.MonthlyPerformance;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.lang.reflect.RecordComponent;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 직렬화 동등성 단위테스트(무DB) — {@link AllowanceDetailResponse}.
 *
 * <p>getAllowanceDetail 의 12키 성공 응답과 2키 에러 응답이 기존 LinkedHashMap 과
 * byte-identical 직렬화되는지(키 순서·null 생략 포함) 검증한다.
 */
class AllowanceDetailResponseSerializationTest {

    private String json(Object o) {
        return DtoTestSupport.json(o);
    }

    @Test
    @DisplayName("성공 12키: 기존 put 순서대로 (employeeInfo…finalCalc, result, message)")
    void success_matches() {
        Map<String, String> oldEmployeeInfo = new LinkedHashMap<>();
        oldEmployeeInfo.put("employeeCode", "M412345");
        oldEmployeeInfo.put("employeeName", "홍길동");
        oldEmployeeInfo.put("rankName", "FC");
        oldEmployeeInfo.put("departmentName", "메가라이프|서울본부");
        oldEmployeeInfo.put("performanceMonth", "202604");
        EmployeeInfo employeeInfo = new EmployeeInfo(
                "M412345",
                "홍길동",
                "FC",
                "메가라이프|서울본부",
                "202604"
        );

        Map<String, Object> monthlyPerformance = new LinkedHashMap<>();
        monthlyPerformance.put("장기_count", 3);
        monthlyPerformance.put("장기_premium", 1000L);
        monthlyPerformance.put("장기_converted", 900L);
        monthlyPerformance.put("일반_count", 1);
        monthlyPerformance.put("일반_premium", 100L);
        monthlyPerformance.put("자동차_count", 2);
        monthlyPerformance.put("자동차_premium", 200L);
        MonthlyPerformance typedMonthlyPerformance = new MonthlyPerformance(
                3,
                1000L,
                900L,
                1,
                100L,
                2,
                200L,
                null,
                null,
                null,
                null,
                null,
                null,
                null
        );

        Map<String, Object> fcRow = new LinkedHashMap<>();
        fcRow.put("insurerCode", "ISR101");
        fcRow.put("insurerName", "메가생명");
        fcRow.put("ltNewCount", 3);
        fcRow.put("ltNewAmount", 300L);
        fcRow.put("ltMaintCount", 1);
        fcRow.put("ltMaintAmount", 100L);
        fcRow.put("generalCount", 1);
        fcRow.put("generalAmount", 50L);
        fcRow.put("autoCount", 2);
        fcRow.put("autoAmount", 50L);
        fcRow.put("total", 500L);
        List<Map<String, Object>> fcCommission = List.of(fcRow);
        List<FcCommissionRow> typedFcCommission = List.of(new FcCommissionRow(
                "ISR101",
                "메가생명",
                3,
                300L,
                1,
                100L,
                1,
                50L,
                2,
                50L,
                500L
        ));

        Map<String, Object> ovRow = new LinkedHashMap<>();
        ovRow.put("item", "OV");
        ovRow.put("count", 1);
        ovRow.put("amount", 200L);
        List<Map<String, Object>> ovCommission = List.of(ovRow);
        List<AmountRow> typedOvCommission = List.of(new AmountRow("OV", 1, 200L));

        List<Map<String, Object>> otherCommission = List.of();
        List<AmountRow> typedOtherCommission = List.of();

        Map<String, Object> finalCalc = new LinkedHashMap<>();
        finalCalc.put("commissionTotal", 700L);
        finalCalc.put("exceptionTaxBase", 0L);
        finalCalc.put("taxBaseTotal", 700L);
        finalCalc.put("withholdingTax", 50L);
        finalCalc.put("withholdingTaxDeduction", 0L);
        finalCalc.put("afterTaxPayment", 650L);
        finalCalc.put("previousPaymentDeduction", 0L);
        finalCalc.put("finalAfterTaxPayment", 650L);
        finalCalc.put("afterTaxDeductionAmount", 0L);
        finalCalc.put("prevMonthUnrecovered", 0L);
        finalCalc.put("currentMonthRefund", 0L);
        finalCalc.put("unrecoveredBalance", 0L);
        finalCalc.put("prevAccumulation", 0L);
        finalCalc.put("currentAccumulation", 0L);
        finalCalc.put("accumulationTotal", 0L);
        finalCalc.put("actualPayment", 650L);
        FinalCalc typedFinalCalc = new FinalCalc(
                700L,
                0L,
                700L,
                50L,
                0L,
                650L,
                0L,
                650L,
                0L,
                0L,
                0L,
                0L,
                0L,
                0L,
                0L,
                650L
        );

        // old: result.put in exact source order
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("employeeInfo", oldEmployeeInfo);
        old.put("monthlyPerformance", monthlyPerformance);
        old.put("fcCommission", fcCommission);
        old.put("fcTotal", 500L);
        old.put("ovCommission", ovCommission);
        old.put("ovTotal", 200L);
        old.put("otherCommission", otherCommission);
        old.put("otherTotal", 0L);
        old.put("commissionTotal", 700L);
        old.put("finalCalc", finalCalc);
        old.put("result", true);
        old.put("message", "조회 성공");

        AllowanceDetailResponse neo = new AllowanceDetailResponse(
                employeeInfo, typedMonthlyPerformance, typedFcCommission, 500L,
                typedOvCommission, 200L, typedOtherCommission, 0L, 700L, typedFinalCalc, true, "조회 성공");

        assertThat(json(neo)).isEqualTo(json(old));
    }

    @Test
    void responseRecordComponentsDoNotExposeMapOrObject() {
        assertRecordComponentsAreTyped(
                AllowanceDetailResponse.class,
                EmployeeInfo.class,
                MonthlyPerformance.class,
                FcCommissionRow.class,
                AmountRow.class,
                FinalCalc.class
        );
    }

    @Test
    @DisplayName("에러 2키: {result, message} (나머지 10키 생략)")
    void error_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", false);
        old.put("message", "조회 실패");

        assertThat(json(AllowanceDetailResponse.error("조회 실패"))).isEqualTo(json(old));
    }

    private static void assertRecordComponentsAreTyped(Class<?>... recordTypes) {
        for (Class<?> recordType : recordTypes) {
            assertThat(Arrays.stream(recordType.getRecordComponents())
                    .map(RecordComponent::getGenericType)
                    .map(Object::toString))
                    .noneMatch(type -> type.contains("java.util.Map") || type.equals("class java.lang.Object"));
        }
    }
}
