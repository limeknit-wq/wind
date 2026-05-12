package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCourse;
import lombok.Data;

@Data
public class ResponseEducationCourse {

    private String message;
    private boolean result;
    private Dto1_EducationCourse content;
}
