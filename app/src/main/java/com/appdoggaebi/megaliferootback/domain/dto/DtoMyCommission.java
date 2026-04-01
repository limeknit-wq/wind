package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoMyCommission {

    private String performanceMonth;
    private Long paidCommission;
    private Long refundCommission;
    private Long actualPayment;
}
