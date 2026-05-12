package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_OverdueLapsed;
import lombok.Data;

import java.util.List;

@Data
public class ResponseOverdueLapsedPage {

    private String message;
    private boolean result;
    private List<Dto0_OverdueLapsed> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
