package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByPolicy;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePayPaymentByPolicyPage {
    private String message;
    private boolean result;
    private List<DtoPayPaymentByPolicy> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
