package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto3_TransferClose;
import lombok.Data;

import java.util.List;

@Data
public class ResponseTransferClosePage {
    private String message;
    private boolean result;
    private List<Dto3_TransferClose> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
