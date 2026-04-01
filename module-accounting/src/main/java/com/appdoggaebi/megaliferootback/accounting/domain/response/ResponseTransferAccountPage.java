package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferAccount;
import lombok.Data;

import java.util.List;

@Data
public class ResponseTransferAccountPage {
    private String message;
    private boolean result;
    private List<DtoTransferAccount> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
