package com.appdoggaebi.megaliferootback.contract.controller.request.insurancecompare;

import lombok.Getter;
import lombok.Setter;

/**
 * 2_insurance-compare/0: 보험상품비교 확인서출력
 */
@Getter
@Setter
public class InsuranceCompare0InsuranceComparisonRequest {

    private String startDate;
    private String endDate;
    private String insuranceCompanyCode;
    private String contractorName;
    private String productName;
    private String storeCode;
    private String employeeCode;
}
