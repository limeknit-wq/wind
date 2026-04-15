package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoFiEmployeeSalaryPay;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFiEmployeeSalaryPayPage {
    private String message;
    private boolean result;
    private List<DtoFiEmployeeSalaryPay> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
