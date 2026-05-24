package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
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
    private Integer amount;                  // CommissionAccumulation.amount (적립금액)
    private Long previousMonthBalance;       // 전월잔액 = 해당 행 이전까지의 적립 누적합
    private Long currentMonthBalance;        // 당월잔액 = 전월잔액 + 금액
    private Integer count;                   // 건수 (요약: 사원별 적립 건수)
    private String repaymentDate;            // CommissionAccumulation.repaymentDate (지급일자)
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
