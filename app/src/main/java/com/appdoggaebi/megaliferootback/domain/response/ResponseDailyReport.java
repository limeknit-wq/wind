package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoDailyReport;
import lombok.Data;

@Data
public class ResponseDailyReport {

    private String message;
    private boolean result;
    private DtoDailyReport content;
}
