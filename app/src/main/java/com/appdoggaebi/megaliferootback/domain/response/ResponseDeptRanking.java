package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoDeptRanking;
import lombok.Data;

@Data
public class ResponseDeptRanking {

    private String message;
    private boolean result;
    private DtoDeptRanking content;
}
