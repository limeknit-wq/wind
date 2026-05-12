package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto2_FiEmployeeSalaryPay;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFiEmployeeSalaryPayPage {
    private String message;
    private boolean result;
    private List<Dto2_FiEmployeeSalaryPay> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
