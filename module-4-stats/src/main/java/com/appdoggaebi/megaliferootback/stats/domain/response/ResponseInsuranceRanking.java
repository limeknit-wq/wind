package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoInsuranceRanking;
import lombok.Data;

@Data
public class ResponseInsuranceRanking {

    private String message;
    private boolean result;
    private DtoInsuranceRanking content;
}
