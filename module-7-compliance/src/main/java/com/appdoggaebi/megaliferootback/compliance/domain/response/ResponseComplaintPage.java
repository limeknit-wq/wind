package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_Complaint;
import lombok.Data;

import java.util.List;

@Data
public class ResponseComplaintPage {

    private String message;
    private boolean result;
    private List<Dto2_Complaint> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
