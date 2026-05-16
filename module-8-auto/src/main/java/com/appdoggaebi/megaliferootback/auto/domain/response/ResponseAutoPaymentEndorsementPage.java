package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoPaymentEndorsement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseAutoPaymentEndorsementPage {
    private String message;
    private boolean result;
    private List<DtoAutoPaymentEndorsement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
