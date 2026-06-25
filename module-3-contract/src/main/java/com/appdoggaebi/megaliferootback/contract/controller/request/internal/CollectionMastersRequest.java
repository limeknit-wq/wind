package com.appdoggaebi.megaliferootback.contract.controller.request.internal;

import lombok.Getter;
import lombok.Setter;

/**
 * 내부용: 수금마스터 조회
 */
@Getter
@Setter
public class CollectionMastersRequest {

    private String insuranceCompanyCode;
    private String policyNumber;
    private String contractorName;
    private String contractStatus;
    private String dateFrom;
    private String dateTo;
}
