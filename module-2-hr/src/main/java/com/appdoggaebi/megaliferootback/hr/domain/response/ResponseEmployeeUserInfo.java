package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeUserInfo;
import lombok.Data;

@Data
public class ResponseEmployeeUserInfo {
    private String message;
    private boolean result;
    private DtoEmployeeUserInfo content;
}
