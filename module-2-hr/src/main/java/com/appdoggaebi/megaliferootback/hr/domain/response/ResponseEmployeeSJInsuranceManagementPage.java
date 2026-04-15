package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeSJInsuranceManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEmployeeSJInsuranceManagementPage {
    private String message;
    private boolean result;
    private List<DtoEmployeeSJInsuranceManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
