package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionDetailEmployee;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionDetailEmployeePage {
    private String message;
    private boolean result;
    private List<DtoCommissionDetailEmployee> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
