package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSales;
import lombok.Data;

import java.util.List;

@Data
public class ResponseImperfectSalesPage {

    private String message;
    private boolean result;
    private List<DtoImperfectSales> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
