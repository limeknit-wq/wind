package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoRetentionRate;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoRetentionRateTerm;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRetentionRatePage {

    private String message;
    private boolean result;
    private List<DtoRetentionRate> content;
    private List<DtoRetentionRateTerm> termContent;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
