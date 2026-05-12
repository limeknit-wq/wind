package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_Complaint;
import lombok.Data;

@Data
public class ResponseComplaint {

    private String message;
    private boolean result;
    private Dto2_Complaint content;
}
