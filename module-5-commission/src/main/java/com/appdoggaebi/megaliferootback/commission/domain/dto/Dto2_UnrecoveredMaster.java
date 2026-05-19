package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import lombok.Data;

@Data
public class Dto2_UnrecoveredMaster {

    private String unrecoveredDate;          // 미환수일자
    private String employeeCode;             // 사원코드
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String headquartersCode;         // 본부코드
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.headquartersName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private Long previousDayAmount;          // 전일금액
    private Long refundAmount;               // 환수금액
    private Long currentDayAmount;           // 당일금액
    private String remarks;                  // 비고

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
