package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDeptRanking;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDeptRankingPage {

    private String message;
    private boolean result;
    private List<DtoDeptRanking> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
