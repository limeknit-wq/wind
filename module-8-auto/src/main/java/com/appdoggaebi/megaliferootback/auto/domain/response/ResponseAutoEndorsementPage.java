package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseAutoEndorsementPage {

    private String message;
    private boolean result;
    private List<DtoAutoEndorsement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
