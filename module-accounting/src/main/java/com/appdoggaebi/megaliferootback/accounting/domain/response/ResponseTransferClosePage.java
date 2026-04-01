package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferClose;
import lombok.Data;

import java.util.List;

@Data
public class ResponseTransferClosePage {
    private String message;
    private boolean result;
    private List<DtoTransferClose> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
