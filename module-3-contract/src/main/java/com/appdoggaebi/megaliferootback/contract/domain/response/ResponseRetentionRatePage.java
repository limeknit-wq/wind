package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_RetentionRate;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRetentionRatePage {

    private String message;
    private boolean result;
    private List<Dto0_RetentionRate> content;
    private List<Dto0_RetentionRate.Term> termContent;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
