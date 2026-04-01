package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoInsuranceCompanyComplaint;
import lombok.Data;

@Data
public class ResponseInsuranceCompanyComplaint {

    private String message;
    private boolean result;
    private DtoInsuranceCompanyComplaint content;
}
