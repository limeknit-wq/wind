package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_InsuranceCompanyComplaint;
import lombok.Data;

@Data
public class ResponseInsuranceCompanyComplaint {

    private String message;
    private boolean result;
    private Dto2_InsuranceCompanyComplaint content;
}
