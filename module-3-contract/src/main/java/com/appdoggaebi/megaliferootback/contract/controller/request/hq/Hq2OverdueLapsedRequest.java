package com.appdoggaebi.megaliferootback.contract.controller.request.hq;

import lombok.Getter;
import lombok.Setter;

/**
 * 0_hq/2: 미유지(연체/실효)
 */
@Getter
@Setter
public class Hq2OverdueLapsedRequest {

    private String storeCode;
    private String insuranceTypeCode;
    private String insuranceCompanyCode;
    private String collectionStatus;
    private String employeeCode;
    private String policyNumber;
    private String contractMonthFrom;
    private String contractMonthTo;
    private String lastPaymentMonthFrom;
    private String lastPaymentMonthTo;
    private String contractorName;
    private String insuredName;
    private String productCategory;
    private String installmentFrom;
    private String installmentTo;
}
