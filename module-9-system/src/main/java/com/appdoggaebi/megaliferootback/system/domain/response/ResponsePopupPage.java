package com.appdoggaebi.megaliferootback.system.domain.response;

import com.appdoggaebi.megaliferootback.system.domain.dto.DtoPopup;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePopupPage {

    private String message;
    private boolean result;
    private List<DtoPopup> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
