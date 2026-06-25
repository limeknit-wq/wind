package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;

import java.math.BigDecimal;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record TransferFundSummaryResponse(
        @JsonProperty("항목명")
        String itemName,

        @JsonProperty("항목상세")
        String itemDetail,

        @JsonProperty("금액")
        BigDecimal amount,

        @JsonProperty("구분")
        String category
) {
    public static TransferFundSummaryResponse of(String itemName, String itemDetail, long amount, String category) {
        String normalizedCategory = category == null || category.isBlank() ? null : category;
        return new TransferFundSummaryResponse(itemName, itemDetail, BigDecimal.valueOf(amount), normalizedCategory);
    }
}
