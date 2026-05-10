package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDailyReportByOrg;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDailyReportByOrgPage {

    private String message;
    private boolean result;
    private List<DtoDailyReportByOrg> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
