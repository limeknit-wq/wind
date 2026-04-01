package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoMyCommission;
import lombok.Data;

import java.util.List;

@Data
public class ResponseMyCommissionPage {

    private String message;
    private boolean result;
    private List<DtoMyCommission> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
