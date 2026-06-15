package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_PaymentByAgent;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePaymentByAgentPage {
    private String message;
    private boolean result;
    private List<Dto1_PaymentByAgent> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
