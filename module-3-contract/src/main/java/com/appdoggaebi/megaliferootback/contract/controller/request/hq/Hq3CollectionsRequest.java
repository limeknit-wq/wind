package com.appdoggaebi.megaliferootback.contract.controller.request.hq;

import lombok.Getter;
import lombok.Setter;

/**
 * 0_hq/3: 수금계약조회
 */
@Getter
@Setter
public class Hq3CollectionsRequest {

    private String storeCode;
    private String lastPaymentMonth;
    private String insuranceTypeCode;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String contractStatus;
    private String contractorName;
    private String insuredName;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String managementMode;
}
