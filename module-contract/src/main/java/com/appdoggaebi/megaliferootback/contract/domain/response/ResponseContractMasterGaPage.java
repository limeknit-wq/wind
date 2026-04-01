package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractMasterGaPage {

    private String message;
    private boolean result;
    private List<DtoContractMasterGa> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
