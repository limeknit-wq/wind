package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto4_EmployeeSJInsuranceManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEmployeeSJInsuranceManagementPage {
    private String message;
    private boolean result;
    private List<Dto4_EmployeeSJInsuranceManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
