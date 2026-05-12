package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_Transfer;
import lombok.Data;

import java.util.List;

@Data
public class ResponseTransferPage {
    private String message;
    private boolean result;
    private List<Dto0_Transfer> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
