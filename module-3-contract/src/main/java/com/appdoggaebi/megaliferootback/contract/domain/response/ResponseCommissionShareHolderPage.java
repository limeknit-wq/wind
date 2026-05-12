package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto1_CommissionShareHolder;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionShareHolderPage {

    private String message;
    private boolean result;
    private List<Dto1_CommissionShareHolder> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
