package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDailyReport;
import lombok.Data;

@Data
public class ResponseDailyReport {

    private String message;
    private boolean result;
    private DtoDailyReport content;
}
