package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseStoreMasterPage {
    private String message;
    private boolean result;
    private List<DtoStoreMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
