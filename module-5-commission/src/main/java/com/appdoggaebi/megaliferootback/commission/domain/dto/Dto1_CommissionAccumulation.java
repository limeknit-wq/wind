package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import lombok.Data;

@Data
public class Dto1_CommissionAccumulation {

    private String accumulationDate;         // ← CommissionAccumulation.accumulationDate (수수료적립.적립일자)
    private String employeeCode;             // ← CommissionAccumulation.employeeCode (수수료적립.사원코드)
    private String employeeName;             // ← [enrichment] SyClosingEmployeeMaster.employeeName (마감사원마스터.사원명)
    private String accumulationType;         // ← CommissionAccumulation.accumulationType (수수료적립.적립구분)
    private String headquartersCode;         // ← CommissionAccumulation.headquartersCode (수수료적립.본부코드)
    private String headquartersName;         // ← [enrichment] SyClosingEmployeeMaster.headquartersName (마감사원마스터.본부명)
    private String branchName;               // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String subBranchName;            // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String centerName;               // ← [enrichment] SyClosingEmployeeMaster.name (마감사원마스터.센터명)
    private String teamName;                 // ← [enrichment] SyClosingEmployeeMaster.teamName (마감사원마스터.팀명)
    private Integer preTaxTotalPayment;      // ← CommissionAccumulation.preTaxTotalPayment (수수료적립.세전지급총액)
    private Integer accumulationTargetAmount; // ← CommissionAccumulation.accumulationTargetAmount (수수료적립.적립대상금액)
    private Integer amount;                  // ← CommissionAccumulation.amount (수수료적립.금액)
    private String repaymentDate;            // ← CommissionAccumulation.repaymentDate (수수료적립.재지급일)
    private String remarks;                  // ← CommissionAccumulation.remarks (수수료적립.비고)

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
