package com.appdoggaebi.megaliferootback.contract.controller.request.hq;

import lombok.Getter;
import lombok.Setter;

/**
 * 0_hq/5: 유지율(확정) FP별
 */
@Getter
@Setter
public class Hq5RetentionRateRequest {

    private String storeCode;
    private String employeeCode;
    private String employeeName;
    private String calculationMonth;
    private String insuranceCompanyCode;
    private String insuranceTypeCode;
    private String employmentStatus;
    private String personnelAttentionStatus;
    private String searchCriteria;
}
