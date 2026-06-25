package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;

public record OvFlatRateRuleSaveRequest(
        @JsonProperty("규정단위")
        @Size(max = 10)
        String ruleUnit,

        @JsonProperty("지점코드")
        @Size(max = 15)
        String storeCode,

        @JsonProperty("FC코드")
        @Size(max = 15)
        String fcCode,

        @JsonProperty("증권번호")
        @Size(max = 20)
        String policyNumber,

        @JsonProperty("조직명")
        @Size(max = 30)
        String orgName,

        @JsonProperty("FC명")
        @Size(max = 20)
        String fcName,

        @JsonProperty("보종")
        @Size(max = 10)
        String productCategory,

        @JsonProperty("보험사코드")
        @Size(max = 50)
        String insuranceCompanyCode,

        @JsonProperty("적용구분")
        @Size(max = 10)
        String applyType,

        @JsonProperty("시작일")
        @NotBlank
        @Size(max = 8)
        @Pattern(regexp = "\\d{8}")
        String startDate,

        @JsonProperty("종료일")
        @NotBlank
        @Size(max = 8)
        @Pattern(regexp = "\\d{8}")
        String endDate,

        @JsonProperty("OV비율")
        @NotNull
        @Digits(integer = 8, fraction = 10)
        BigDecimal ovRate,

        @JsonProperty("OV기준")
        @NotBlank
        @Size(max = 10)
        String ovBasis,

        @JsonProperty("OV산출방식")
        @NotBlank
        @Size(max = 10)
        String ovCalcMethod,

        @JsonProperty("OV수령자코드")
        @Size(max = 15)
        String ovRecipientCode,

        @JsonProperty("OV수령자직책")
        @Size(max = 10)
        String ovRecipientPosition,

        @JsonProperty("OV수령자명")
        @Size(max = 20)
        String ovRecipientName,

        @JsonProperty("비고")
        @Size(max = 200)
        String remarks,

        @JsonProperty("사용여부")
        @Size(max = 1)
        String useYn,

        @JsonProperty("규정타입")
        @Size(max = 10)
        String ruleType,

        @JsonProperty("등록자")
        @Size(max = 15)
        String registrar
) {
}
