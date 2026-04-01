package com.appdoggaebi.megaliferootback.compliance.domain.request;

import lombok.Data;

@Data
public class RequestSanction {

    private String receptionDate;
    private String colUnnamed;
    private String Classification;
    private String Detail;
    private String sanctionCategory;
    private String sanctionDetailType;
    private String relatedEmployeeCode;
    private String remarks;
}
