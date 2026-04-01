package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByItem;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePayPaymentByItemPage {
    private String message;
    private boolean result;
    private List<DtoPayPaymentByItem> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
