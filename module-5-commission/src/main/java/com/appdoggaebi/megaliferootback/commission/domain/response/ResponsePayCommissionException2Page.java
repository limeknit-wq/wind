package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto0_PayCommissionException2;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePayCommissionException2Page {
    private String message;
    private boolean result;
    private List<Dto0_PayCommissionException2> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
