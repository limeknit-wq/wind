package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionDetailEmployee;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionDetailEmployeePage {
    private String message;
    private boolean result;
    private List<Dto1_CommissionDetailEmployee> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
