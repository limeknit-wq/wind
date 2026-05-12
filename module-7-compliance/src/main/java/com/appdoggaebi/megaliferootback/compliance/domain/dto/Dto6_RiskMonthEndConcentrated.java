package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto6_RiskMonthEndConcentrated {

    private String performanceMonth;
    private String category;
    private String employeeCode;
    private String insuranceCompanyCode;
    private String insuranceTypeCode;
    private Integer newContractCount;
    private Long newContractPremium;
    private BigDecimal countRate;
    private BigDecimal premiumRate;
    private Integer Count;
    private Long Premium;
    private Integer Count2;
    private Long Premium2;
    private Integer Count3;
    private Long Premium3;

    public Dto6_RiskMonthEndConcentrated(RiskOMOChJJContract entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.category = entity.getCategory();
        this.employeeCode = entity.getEmployeeCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.insuranceTypeCode = entity.getInsuranceTypeCode();
        this.newContractCount = entity.getNewContractCount();
        this.newContractPremium = entity.getNewContractPremium();
        this.countRate = entity.getCountRate();
        this.premiumRate = entity.getPremiumRate();
        this.Count = entity.getCount();
        this.Premium = entity.getPremium();
        this.Count2 = entity.getCount2();
        this.Premium2 = entity.getPremium2();
        this.Count3 = entity.getCount3();
        this.Premium3 = entity.getPremium3();
    }
}
