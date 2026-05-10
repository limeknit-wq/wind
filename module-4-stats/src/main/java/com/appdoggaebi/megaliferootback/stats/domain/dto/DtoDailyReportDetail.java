package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoDailyReportDetail {

    private String policyNo;
    private String collectorName;
    private String insurerName;
    private String productName;
    private String productType;
    private Long monthlyPremium;
    private Long paidPremium;
    private Long convertedPremium;
    private Long adjustedConverted;
    private String paymentMethod;
    private String contractDate;
    private String expiryDate;
    private String contractStatus;
    private String contractor;
    private String division;
    private String headquarters;
}
