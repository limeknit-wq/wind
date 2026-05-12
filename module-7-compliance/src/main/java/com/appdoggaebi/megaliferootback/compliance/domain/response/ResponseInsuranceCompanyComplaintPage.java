package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_InsuranceCompanyComplaint;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceCompanyComplaintPage {

    private String message;
    private boolean result;
    private List<Dto2_InsuranceCompanyComplaint> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
