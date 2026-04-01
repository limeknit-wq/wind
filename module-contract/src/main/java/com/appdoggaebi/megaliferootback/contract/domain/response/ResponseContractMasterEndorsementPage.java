package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterEndorsement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractMasterEndorsementPage {

    private String message;
    private boolean result;
    private List<DtoContractMasterEndorsement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
