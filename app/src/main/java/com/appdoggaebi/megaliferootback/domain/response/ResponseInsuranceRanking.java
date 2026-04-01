package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoInsuranceRanking;
import lombok.Data;

@Data
public class ResponseInsuranceRanking {

    private String message;
    private boolean result;
    private DtoInsuranceRanking content;
}
