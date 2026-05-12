package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import lombok.Data;

@Data
public class Dto0_CollectionNumberManagement {

    private String performanceMonth;       // ← CollectionNumberManagement.performanceMonth (증번관리.업적년월)
    private Long seq;                      // ← CollectionNumberManagement.seq (증번관리.SEQ)
    private String insuranceCompanyName;   // ← CollectionNumberManagement.insuranceCompanyName (증번관리.보험사명)
    private String insuranceCompanyCode;   // ← CollectionNumberManagement.insuranceCompanyCode (증번관리.보험사코드)
    private String businessUnitName;       // ← CollectionNumberManagement.businessUnitName (증번관리.사업단명)
    private String businessUnitCode2;      // ← CollectionNumberManagement.businessUnitCode2 (증번관리.사업단코드)
    private String agentCode;              // ← CollectionNumberManagement.agentCode (증번관리.사용인코드)
    private String employeeName;           // ← CollectionNumberManagement.employeeName (증번관리.사원명)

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
