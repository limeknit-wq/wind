package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoMyInfo;
import lombok.Data;

@Data
public class ResponseMyInfo {

    private String message;
    private boolean result;
    private DtoMyInfo content;
}
