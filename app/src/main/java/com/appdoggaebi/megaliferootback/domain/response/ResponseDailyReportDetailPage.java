package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoDailyReportDetail;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDailyReportDetailPage {

    private String message;
    private boolean result;
    private List<DtoDailyReportDetail> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
