package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_EmployeeUserInfo;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEmployeeUserInfoPage {
    private String message;
    private boolean result;
    private List<Dto3_EmployeeUserInfo> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
