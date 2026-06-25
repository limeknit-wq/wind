package com.appdoggaebi.megaliferootback.contract.controller.request.businessunit;

import lombok.Getter;
import lombok.Setter;

/**
 * 1_business-unit/0: 계약등록(사업단) + 1_business-unit/1: 계약현황(사업단/조직) + 1_business-unit/2: 간편계약등록
 */
@Getter
@Setter
public class BusinessUnit0ContractsGaRequest {

    private String partnerCompany;
    private String policyNumber;
    private String contractDateFrom;
    private String contractDateTo;
    private String contractStatus;
    private String contractor;
    private String insured;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String contractType;
    private String insuranceTypeCode;
    private String productCategory;
    private String storeCode;
    private String paymentMethod;
    private String managementMode;
    private String collectionStatus;
    private boolean includeClosedDismissed;
    private boolean simpleRegistrationOnly;
    private String productName;
    private String productCode;
    private String contractorPhone;
    private String birthDate;
    private String recruitEmployeeName;
    private String collectionEmployeeName;
}
