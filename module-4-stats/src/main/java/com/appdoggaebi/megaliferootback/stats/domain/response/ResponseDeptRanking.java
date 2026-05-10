package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDeptRanking;
import lombok.Data;

@Data
public class ResponseDeptRanking {

    private String message;
    private boolean result;
    private DtoDeptRanking content;
}
