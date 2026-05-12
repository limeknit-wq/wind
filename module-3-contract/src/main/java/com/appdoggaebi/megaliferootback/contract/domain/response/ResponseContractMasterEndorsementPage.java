package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMasterEndorsement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractMasterEndorsementPage {

    private String message;
    private boolean result;
    private List<Dto0_ContractMasterEndorsement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
