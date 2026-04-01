package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoBGGJ;
import lombok.Data;

import java.util.List;

@Data
public class ResponseAutoBGGJPage {

    private String message;
    private boolean result;
    private List<DtoAutoBGGJ> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
