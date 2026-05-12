package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import lombok.Data;

@Data
public class Dto1_CommissionAccumulation {

    private String accumulationDate;         // CommissionAccumulation.accumulationDate (수수료적립.적립일자)
    private String employeeCode;             // CommissionAccumulation.employeeCode (수수료적립.사원코드)
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String accumulationType;         // 적립구분 | CommissionAccumulation.accumulationType
    private String headquartersCode;
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.headquartersName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String centerName;               // 센터(팀)명 | SyClosingEmployeeMaster.name
    private String teamName;                 // 팀명 | SyClosingEmployeeMaster.teamName
    private Integer preTaxTotalPayment;      // CommissionAccumulation.preTaxTotalPayment (수수료적립.세전지급총액)
    private Integer accumulationTargetAmount; // CommissionAccumulation.accumulationTargetAmount (수수료적립.적립대상금액)
    private Integer amount;                  // CommissionAccumulation.amount (수수료적립.금액)
    private String repaymentDate;            // CommissionAccumulation.repaymentDate (수수료적립.재지급일)
    private String remarks;                  // CommissionAccumulation.remarks (수수료적립.비고)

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
