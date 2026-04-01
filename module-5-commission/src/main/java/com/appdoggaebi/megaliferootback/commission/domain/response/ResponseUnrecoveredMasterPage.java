package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoUnrecoveredMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseUnrecoveredMasterPage {
    private String message;
    private boolean result;
    private List<DtoUnrecoveredMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
