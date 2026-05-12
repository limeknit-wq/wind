package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto10_Sanction;
import lombok.Data;

import java.util.List;

@Data
public class ResponseSanctionPage {

    private String message;
    private boolean result;
    private List<Dto10_Sanction> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
