package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto5_RiskDuplicateContract {

    private String baseMonth;
    private String relatedEmployeeCode;
    private String Yn;
    private Long PreviousMonth_Count;
    private Long PreviousMonth_Premium;
    private Long PreviousMonth_Count2;
    private Long PreviousMonth_Premium2;
    private Long currentMonth_Count;
    private Long currentMonth_Premium;
    private Long Count;
    private Long Premium;
    private Long Count2;
    private Long Premium2;
    private Long Count3;
    private Long Premium3;
    private BigDecimal CountRate;
    private BigDecimal PremiumRate;
    private Long guaranteeInsurance;
    private String rMSGrade;

    public Dto5_RiskDuplicateContract(RiskContractDGSGSCurrentMonth entity) {
        this.baseMonth = entity.getBaseMonth();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.Yn = entity.getYn();
        this.PreviousMonth_Count = entity.getPreviousMonth_Count();
        this.PreviousMonth_Premium = entity.getPreviousMonth_Premium();
        this.PreviousMonth_Count2 = entity.getPreviousMonth_Count2();
        this.PreviousMonth_Premium2 = entity.getPreviousMonth_Premium2();
        this.currentMonth_Count = entity.getCurrentMonth_Count();
        this.currentMonth_Premium = entity.getCurrentMonth_Premium();
        this.Count = entity.getCount();
        this.Premium = entity.getPremium();
        this.Count2 = entity.getCount2();
        this.Premium2 = entity.getPremium2();
        this.Count3 = entity.getCount3();
        this.Premium3 = entity.getPremium3();
        this.CountRate = entity.getCountRate();
        this.PremiumRate = entity.getPremiumRate();
        this.guaranteeInsurance = entity.getGuaranteeInsurance();
        this.rMSGrade = entity.getRMSGrade();
    }
}
