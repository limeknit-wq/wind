package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractView;
import lombok.Data;

import java.util.List;

@Data
public class ResponseAutoContractViewPage {
    private String message;
    private boolean result;
    private List<DtoAutoContractView> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
