package com.appdoggaebi.megaliferootback.contract.controller.request.hq;

import lombok.Getter;
import lombok.Setter;

/**
 * 0_hq/1: 계약현황(본사) + 0_hq/4: 계약현황(조직)
 */
@Getter
@Setter
public class Hq1ContractsRequest {

    private String insuranceCompanyCode;
    private String policyNumber;
    private String contractDateFrom;
    private String contractDateTo;
    private String contractStatus;
    private String contractorName;
    private String insuredName;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String contractType;
    private String insuranceTypeCode;
    private String productGroup;
    private String storeCode;
    private String collectionStatus;
    private String contractTransferType;
    private String paymentMethod;
    private String lastPaymentMonthFrom;
    private String lastPaymentMonthTo;
    private String managementMode;
    private String employeeStatus;
    private boolean includeClosedDismissed;
}
