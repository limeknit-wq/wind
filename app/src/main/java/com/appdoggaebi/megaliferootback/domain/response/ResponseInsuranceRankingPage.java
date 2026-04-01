package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoInsuranceRanking;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceRankingPage {

    private String message;
    private boolean result;
    private List<DtoInsuranceRanking> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
