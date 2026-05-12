package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto5_SeizureManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseSeizureManagementPage {
    private String message;
    private boolean result;
    private List<Dto5_SeizureManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
