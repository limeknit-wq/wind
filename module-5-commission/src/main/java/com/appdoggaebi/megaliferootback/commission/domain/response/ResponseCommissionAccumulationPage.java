package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionAccumulation;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionAccumulationPage {
    private String message;
    private boolean result;
    private List<DtoCommissionAccumulation> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
