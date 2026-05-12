package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import lombok.Data;

@Data
public class Dto1_CommissionAccumulation {

    private String accumulationDate;
    private String employeeCode;
    private String employeeName;
    private String accumulationType;
    private String headquartersCode;
    private String headquartersName;
    private String branchName;
    private String subBranchName;
    private String centerName;
    private String teamName;
    private Integer preTaxTotalPayment;
    private Integer accumulationTargetAmount;
    private Integer amount;
    private String repaymentDate;
    private String remarks;

    public Dto1_CommissionAccumulation(CommissionAccumulation entity) {
        this.accumulationDate = entity.getAccumulationDate();
        this.employeeCode = entity.getEmployeeCode();
        this.accumulationType = entity.getAccumulationType();
        this.headquartersCode = entity.getHeadquartersCode();
        this.preTaxTotalPayment = entity.getPreTaxTotalPayment();
        this.accumulationTargetAmount = entity.getAccumulationTargetAmount();
        this.amount = entity.getAmount();
        this.repaymentDate = entity.getRepaymentDate();
        this.remarks = entity.getRemarks();
    }
}
