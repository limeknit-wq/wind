package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto0_InsuranceBranchCode;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceBranchCodePage {
    private String message;
    private boolean result;
    private List<Dto0_InsuranceBranchCode> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
