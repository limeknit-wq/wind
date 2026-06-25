package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

import java.util.List;

/**
 * 수수료명세서 상세보기(getAllowanceDetail) 응답 래퍼 (record, Lombok 미사용).
 *
 * <p>기존 컨트롤러/서비스가 {@code LinkedHashMap} 으로 만들던 12키 중첩 응답을 타입드로 대체한다.
 * 필드 선언 순서가 기존 put 순서와 동일하고(employeeInfo→…→finalCalc→result→message),
 * {@link JsonInclude.Include#NON_NULL} 로 에러 분기({result,message}만)를 byte-identical 재현한다.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "수수료명세서 상세보기 응답 (성공 12키 / 에러 {result,message})")
public record AllowanceDetailResponse(
        EmployeeInfo employeeInfo,
        MonthlyPerformance monthlyPerformance,
        List<FcCommissionRow> fcCommission,
        Long fcTotal,
        List<AmountRow> ovCommission,
        Long ovTotal,
        List<AmountRow> otherCommission,
        Long otherTotal,
        Long commissionTotal,
        FinalCalc finalCalc,
        Boolean result,
        String message
) {
    /** 에러: {result:false, message}. (나머지 필드 생략) */
    public static AllowanceDetailResponse error(String message) {
        return new AllowanceDetailResponse(null, null, null, null, null, null, null, null, null, null, false, message);
    }

    public record EmployeeInfo(
            String employeeCode,
            String employeeName,
            String rankName,
            String departmentName,
            String performanceMonth
    ) {
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record MonthlyPerformance(
            @JsonProperty("장기_count") Integer longTermCount,
            @JsonProperty("장기_premium") Long longTermPremium,
            @JsonProperty("장기_converted") Long longTermConverted,
            @JsonProperty("일반_count") Integer generalCount,
            @JsonProperty("일반_premium") Long generalPremium,
            @JsonProperty("자동차_count") Integer autoCount,
            @JsonProperty("자동차_premium") Long autoPremium,
            @JsonProperty("refund_장기_count") Integer refundLongTermCount,
            @JsonProperty("refund_장기_premium") Long refundLongTermPremium,
            @JsonProperty("refund_장기_converted") Long refundLongTermConverted,
            @JsonProperty("refund_일반_count") Integer refundGeneralCount,
            @JsonProperty("refund_일반_premium") Long refundGeneralPremium,
            @JsonProperty("refund_자동차_count") Integer refundAutoCount,
            @JsonProperty("refund_자동차_premium") Long refundAutoPremium
    ) {
    }

    public record FcCommissionRow(
            String insurerCode,
            String insurerName,
            Integer ltNewCount,
            Long ltNewAmount,
            Integer ltMaintCount,
            Long ltMaintAmount,
            Integer generalCount,
            Long generalAmount,
            Integer autoCount,
            Long autoAmount,
            Long total
    ) {
    }

    public record AmountRow(
            String item,
            Integer count,
            Long amount
    ) {
    }

    public record FinalCalc(
            Long commissionTotal,
            Long exceptionTaxBase,
            Long taxBaseTotal,
            Long withholdingTax,
            Long withholdingTaxDeduction,
            Long afterTaxPayment,
            Long previousPaymentDeduction,
            Long finalAfterTaxPayment,
            Long afterTaxDeductionAmount,
            Long prevMonthUnrecovered,
            Long currentMonthRefund,
            Long unrecoveredBalance,
            Long prevAccumulation,
            Long currentAccumulation,
            Long accumulationTotal,
            Long actualPayment
    ) {
    }
}
