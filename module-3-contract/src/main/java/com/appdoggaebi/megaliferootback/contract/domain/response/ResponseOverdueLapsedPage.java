package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoOverdueLapsed;
import lombok.Data;

import java.util.List;

@Data
public class ResponseOverdueLapsedPage {

    private String message;
    private boolean result;
    private List<DtoOverdueLapsed> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
