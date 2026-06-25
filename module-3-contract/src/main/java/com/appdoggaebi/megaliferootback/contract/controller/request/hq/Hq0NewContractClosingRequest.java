package com.appdoggaebi.megaliferootback.contract.controller.request.hq;

import lombok.Getter;
import lombok.Setter;

/**
 * 0_hq/0: 신계약마감
 */
@Getter
@Setter
public class Hq0NewContractClosingRequest {

    private String insuranceCompanyCode;
    private String contractDateFrom;
    private String contractDateTo;
    private String contractStatus;
    private String collectionStatus;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String contractType;
    private String insuranceTypeCode;
    private String policyNumber;
    private String contractorName;
    private String insuredName;
    private String storeCode;
    private String managementMode;
}
