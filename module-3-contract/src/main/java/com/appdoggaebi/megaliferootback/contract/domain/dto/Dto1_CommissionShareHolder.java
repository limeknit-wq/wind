package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto1_CommissionShareHolder {

    private Integer contractCode;            // CommissionShareHolder.contractCode (수수료공유자.계약코드)
    private String insuranceCompanyCode;     // CommissionShareHolder.insuranceCompanyCode (수수료공유자.보험사코드)
    private String policyNumber;             // CommissionShareHolder.policyNumber (수수료공유자.증권번호)
    private String employeeCode;             // CommissionShareHolder.employeeCode (수수료공유자.사원코드)
    private String shareType;                // CommissionShareHolder.shareType (수수료공유자.공유구분)
    private BigDecimal shareRate;            // CommissionShareHolder.shareRate (수수료공유자.공유율)
    private String remarks;                  // CommissionShareHolder.remarks (수수료공유자.비고)
    private String closingMonth;             // CommissionShareHolder.closingMonth (수수료공유자.마감년월)
    private String registrar;                // CommissionShareHolder.registrar (수수료공유자.등록자)
    private LocalDateTime systemDate;        // CommissionShareHolder.systemDate (수수료공유자.시스템일자)
    private String modifier;                 // CommissionShareHolder.modifier (수수료공유자.수정자)
    private LocalDateTime modifyDate;        // CommissionShareHolder.modifyDate (수수료공유자.수정일자)

    private String employeeName;             // 공유사원명 | Employee.employeeName
    private String insuranceCompanyName;     // 보험사명 | SY_HRCODE
    private String businessUnitName;         // 사업단명 | StoreMaster.storeName
    private String headquartersName;         // 본부 | StoreMaster.storeName
    private String subBranchName;            // 지점 | StoreMaster.storeName
    private String centerName;               // 센터(팀) | StoreMaster.storeName
    private String teamName;                 // 팀 | StoreMaster.storeName

    public Dto1_CommissionShareHolder(CommissionShareHolder entity) {
        this.contractCode = entity.getContractCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.employeeCode = entity.getEmployeeCode();
        this.shareType = entity.getShareType();
        this.shareRate = entity.getShareRate();
        this.remarks = entity.getRemarks();
        this.closingMonth = entity.getClosingMonth();
        this.registrar = entity.getRegistrar();
        this.systemDate = entity.getSystemDate();
        this.modifier = entity.getModifier();
        this.modifyDate = entity.getModifyDate();
    }
}
