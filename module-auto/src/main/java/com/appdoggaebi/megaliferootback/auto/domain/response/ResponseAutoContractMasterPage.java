package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseAutoContractMasterPage {

    private String message;
    private boolean result;
    private List<DtoAutoContractMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
