package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import lombok.Data;

@Data
public class Dto0_CollectionNumberManagement {

    private String performanceMonth;
    private Long seq;
    private String insuranceCompanyName;
    private String insuranceCompanyCode;
    private String businessUnitName;
    private String businessUnitCode2;
    private String agentCode;
    private String employeeName;

    public Dto0_CollectionNumberManagement(CollectionNumberManagement entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.seq = entity.getSeq();
        this.insuranceCompanyName = entity.getInsuranceCompanyName();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.businessUnitName = entity.getBusinessUnitName();
        this.businessUnitCode2 = entity.getBusinessUnitCode2();
        this.agentCode = entity.getAgentCode();
        this.employeeName = entity.getEmployeeName();
    }
}
