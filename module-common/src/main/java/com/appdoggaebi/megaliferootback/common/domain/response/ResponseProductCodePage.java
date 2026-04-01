package com.appdoggaebi.megaliferootback.common.domain.response;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoProductCode;
import lombok.Data;

import java.util.List;

@Data
public class ResponseProductCodePage {
    private String message;
    private boolean result;
    private List<DtoProductCode> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
