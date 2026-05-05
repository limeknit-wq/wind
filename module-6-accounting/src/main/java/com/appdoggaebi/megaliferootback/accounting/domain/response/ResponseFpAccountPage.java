package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoFpAccount;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFpAccountPage {
    private String message;
    private boolean result;
    private List<DtoFpAccount> content;
    private long totalElements;
}
