package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import lombok.Data;

@Data
public class Dto2_UnrecoveredMaster {

    private String unrecoveredDate;          // UnrecoveredMaster.unrecoveredDate (미환수마스터.미환수일자)
    private String employeeCode;             // UnrecoveredMaster.employeeCode (미환수마스터.사원코드)
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String headquartersCode;
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.headquartersName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private Long previousDayAmount;          // UnrecoveredMaster.previousDayAmount (미환수마스터.전일금액)
    private Long refundAmount;               // UnrecoveredMaster.refundAmount (미환수마스터.환수금액)
    private Long currentDayAmount;           // UnrecoveredMaster.currentDayAmount (미환수마스터.당일금액)
    private String remarks;                  // UnrecoveredMaster.remarks (미환수마스터.비고)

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
