package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoSeizureManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseSeizureManagementPage {
    private String message;
    private boolean result;
    private List<DtoSeizureManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
