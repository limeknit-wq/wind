package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionSummaryEmployee;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionSummaryEmployeePage {
    private String message;
    private boolean result;
    private List<DtoCommissionSummaryEmployee> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
