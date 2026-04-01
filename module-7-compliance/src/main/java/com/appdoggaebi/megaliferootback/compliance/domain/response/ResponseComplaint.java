package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoComplaint;
import lombok.Data;

@Data
public class ResponseComplaint {

    private String message;
    private boolean result;
    private DtoComplaint content;
}
