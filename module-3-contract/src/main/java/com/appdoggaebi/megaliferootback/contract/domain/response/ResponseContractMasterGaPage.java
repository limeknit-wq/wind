package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMasterGa;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractMasterGaPage {

    private String message;
    private boolean result;
    private List<Dto0_ContractMasterGa> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
    /** 전체 합계 (paidPremium, convertedPremium 등) */
    private ContractGaSummaryResponse summary;
}
