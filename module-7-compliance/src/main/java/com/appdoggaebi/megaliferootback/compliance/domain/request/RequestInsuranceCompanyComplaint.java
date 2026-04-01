package com.appdoggaebi.megaliferootback.compliance.domain.request;

import lombok.Data;

@Data
public class RequestInsuranceCompanyComplaint {

    private String receptionDate;
    private String processingCategory;
    private String complaintCategory;
    private String complaintContent;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String relatedEmployeeCode;
}
