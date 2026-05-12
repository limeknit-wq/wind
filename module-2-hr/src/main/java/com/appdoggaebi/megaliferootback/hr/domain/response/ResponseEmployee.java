package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_Employee;
import lombok.Data;

@Data
public class ResponseEmployee {
    private String message;
    private boolean result;
    private Dto3_Employee content;
}
