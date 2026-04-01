package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoInsuranceCompanyComplaint;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceCompanyComplaintPage {

    private String message;
    private boolean result;
    private List<DtoInsuranceCompanyComplaint> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
