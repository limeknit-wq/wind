package com.appdoggaebi.megaliferootback.common.domain.response;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoCommonCode;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommonCodePage {
    private String message;
    private boolean result;
    private List<DtoCommonCode> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
