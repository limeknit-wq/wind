package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployee;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEmployeePage {
    private String message;
    private boolean result;
    private List<DtoEmployee> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
