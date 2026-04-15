package com.appdoggaebi.megaliferootback.system.domain.response;

import com.appdoggaebi.megaliferootback.system.domain.dto.DtoIsIncomeClose;
import lombok.Data;

import java.util.List;

@Data
public class ResponseIsIncomeClosePage {
    private String message;
    private boolean result;
    private List<DtoIsIncomeClose> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
