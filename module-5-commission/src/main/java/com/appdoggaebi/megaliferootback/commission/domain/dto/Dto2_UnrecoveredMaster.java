package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayUnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import lombok.Data;

@Data
@lombok.NoArgsConstructor
public class Dto2_UnrecoveredMaster {

    private String unrecoveredDate;          // 지급년월 (Pay_미환수마스터.지급년월)
    private String employeeCode;             // 사원코드
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster
    private String headquartersCode;         // 본부코드
    private String headquartersName;         // 사업단명
    private String branchName;               // 본부명
    private String subBranchName;            // 지점명
    private Long previousDayAmount;          // 전월금액 (Pay_미환수마스터.전월금액)
    private Long refundAmount;               // 환수금액
    private Long currentDayAmount;           // 당월금액 (Pay_미환수마스터.당월금액)
    private String remarks;                  // 비고
    private Long serialNumber;               // 일련번호 (Pay_미환수마스터 PK)
    private Integer count;                   // 건수 (요약용)

    /** Pay_미환수마스터 기준 생성자 (SP 정합 테이블) */
    public Dto2_UnrecoveredMaster(PayUnrecoveredMaster entity) {
        this.unrecoveredDate = entity.getPayment();
        this.employeeCode = entity.getEmployeeCode();
        this.previousDayAmount = entity.getPreviousMonthAmount();
        this.refundAmount = entity.getRefundAmount();
        this.currentDayAmount = entity.getCurrentMonthAmount();
        this.remarks = entity.getRemarks();
        this.serialNumber = entity.getSerialNumber();
    }

    /** @deprecated 미환수마스터(구 테이블) 기준 — 하위 호환용 */
    @Deprecated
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
