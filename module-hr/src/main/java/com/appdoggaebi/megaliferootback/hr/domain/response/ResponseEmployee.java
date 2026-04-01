package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployee;
import lombok.Data;

@Data
public class ResponseEmployee {
    private String message;
    private boolean result;
    private DtoEmployee content;
}
