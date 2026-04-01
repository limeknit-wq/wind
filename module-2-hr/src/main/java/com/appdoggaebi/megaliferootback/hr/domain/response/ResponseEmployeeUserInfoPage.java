package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeUserInfo;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEmployeeUserInfoPage {
    private String message;
    private boolean result;
    private List<DtoEmployeeUserInfo> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
