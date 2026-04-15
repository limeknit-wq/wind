package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoDailyReportByOrg {

    private String storeCode;
    private String orgName;
    private Integer headCount;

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
