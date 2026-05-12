package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_PaymentHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePaymentHistoryPage {

    private String message;
    private boolean result;
    private List<Dto0_PaymentHistory> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
