package com.appdoggaebi.megaliferootback.contract.controller.request.collectiontransfer;

import lombok.Getter;
import lombok.Setter;

/**
 * 3_collection-transfer/0: 수금이관 조회
 */
@Getter
@Setter
public class CollectionTransfer0Request {

    private String storeCode;
    private String transferDateFrom;
    private String transferDateTo;
    private String sentEmployeeCode;
    private String receivedEmployeeCode;
    private String transferType;
    private String transferReason;
    private String orgCriteria;
}
