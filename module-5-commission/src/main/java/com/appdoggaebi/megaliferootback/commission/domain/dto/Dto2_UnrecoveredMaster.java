package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import lombok.Data;

@Data
public class Dto2_UnrecoveredMaster {

    private String unrecoveredDate;
    private String employeeCode;
    private String employeeName;
    private String headquartersCode;
    private String headquartersName;
    private String branchName;
    private String subBranchName;
    private Long previousDayAmount;
    private Long refundAmount;
    private Long currentDayAmount;
    private String remarks;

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
