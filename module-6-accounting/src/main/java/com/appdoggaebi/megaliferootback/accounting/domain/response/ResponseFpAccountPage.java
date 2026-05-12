package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto2_FpAccount;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFpAccountPage {
    private String message;
    private boolean result;
    private List<Dto2_FpAccount> content;
    private long totalElements;
}
