package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDailyReportByPerson;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDailyReportByPersonPage {

    private String message;
    private boolean result;
    private List<DtoDailyReportByPerson> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
