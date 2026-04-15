package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoDailyReportByPerson {

    private String employeeNo;
    private String employeeName;
    private String storeCode;
    private String orgName;
    private String salaryType;
    private String appointDate;
    private Double convertedMonths;

    // 수금 (Collection)
    private Integer collectionCount;
    private Long collectionPremium;
    private Long collectionConvertedPremium;
    private Long collectionAdjustedConverted;

    // 유지 (Maintenance)
    private Integer maintenanceCount;
    private Long maintenancePremium;
    private Long maintenanceConvertedPremium;
    private Long maintenanceAdjustedConverted;

    // 합산
    private Long totalConvertedPremium;
    private Long totalAdjustedConverted;
}
