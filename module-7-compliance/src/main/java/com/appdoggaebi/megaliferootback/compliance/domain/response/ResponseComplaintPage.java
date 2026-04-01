package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoComplaint;
import lombok.Data;

import java.util.List;

@Data
public class ResponseComplaintPage {

    private String message;
    private boolean result;
    private List<DtoComplaint> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
