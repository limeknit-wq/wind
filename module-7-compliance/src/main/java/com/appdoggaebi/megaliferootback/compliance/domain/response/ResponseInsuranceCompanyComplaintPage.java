package com.appdoggaebi.megaliferootback.compliance.domain.response;

import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
public class ResponseInsuranceCompanyComplaintPage {

    private String message;
    private boolean result;
    private List<Map<String, Object>> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
