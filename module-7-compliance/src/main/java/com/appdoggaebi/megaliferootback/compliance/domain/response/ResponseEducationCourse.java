package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCourse;
import lombok.Data;

@Data
public class ResponseEducationCourse {

    private String message;
    private boolean result;
    private DtoEducationCourse content;
}
