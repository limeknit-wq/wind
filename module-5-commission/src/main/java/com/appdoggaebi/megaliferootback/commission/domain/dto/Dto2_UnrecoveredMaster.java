package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import lombok.Data;

@Data
public class Dto2_UnrecoveredMaster {

    private String unrecoveredDate;          // UnrecoveredMaster.unrecoveredDate
    private String employeeCode;             // UnrecoveredMaster.employeeCode
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String headquartersCode;
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.headquartersName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private Long previousDayAmount;          // UnrecoveredMaster.previousDayAmount
    private Long refundAmount;               // UnrecoveredMaster.refundAmount
    private Long currentDayAmount;           // UnrecoveredMaster.currentDayAmount
    private String remarks;                  // UnrecoveredMaster.remarks

    public Dto2_UnrecoveredMaster(UnrecoveredMaster entity) {
        this.unrecoveredDate = entity.getUnrecoveredDate();
        this.employeeCode = entity.getEmployeeCode();
        this.headquartersCode = entity.getHeadquartersCode();
        this.previousDayAmount = entity.getPreviousDayAmount();
        this.refundAmount = entity.getRefundAmount();
        this.currentDayAmount = entity.getCurrentDayAmount();
        this.remarks = entity.getRemarks();
    }
}
