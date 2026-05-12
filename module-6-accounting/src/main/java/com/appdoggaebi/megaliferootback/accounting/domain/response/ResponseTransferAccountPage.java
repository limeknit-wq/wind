package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_TransferAccount;
import lombok.Data;

import java.util.List;

@Data
public class ResponseTransferAccountPage {
    private String message;
    private boolean result;
    private List<Dto0_TransferAccount> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
