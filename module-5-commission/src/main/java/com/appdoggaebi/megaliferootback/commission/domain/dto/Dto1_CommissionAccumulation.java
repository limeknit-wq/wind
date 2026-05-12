package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import lombok.Data;

@Data
public class Dto1_CommissionAccumulation {

    private String accumulationDate;         // CommissionAccumulation.accumulationDate
    private String employeeCode;             // CommissionAccumulation.employeeCode
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String accumulationType;         // 적립구분 | CommissionAccumulation.accumulationType
    private String headquartersCode;
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.headquartersName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String centerName;               // 센터(팀)명 | SyClosingEmployeeMaster.name
    private String teamName;                 // 팀명 | SyClosingEmployeeMaster.teamName
    private Integer preTaxTotalPayment;      // CommissionAccumulation.preTaxTotalPayment
    private Integer accumulationTargetAmount; // CommissionAccumulation.accumulationTargetAmount
    private Integer amount;                  // CommissionAccumulation.amount
    private String repaymentDate;            // CommissionAccumulation.repaymentDate
    private String remarks;                  // CommissionAccumulation.remarks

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
