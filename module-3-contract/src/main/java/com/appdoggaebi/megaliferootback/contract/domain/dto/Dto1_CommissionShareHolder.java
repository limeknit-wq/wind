package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto1_CommissionShareHolder {

    private Integer contractCode;            // CommissionShareHolder.contractCode
    private String insuranceCompanyCode;     // CommissionShareHolder.insuranceCompanyCode
    private String policyNumber;             // CommissionShareHolder.policyNumber
    private String employeeCode;             // CommissionShareHolder.employeeCode
    private String shareType;                // CommissionShareHolder.shareType
    private BigDecimal shareRate;            // CommissionShareHolder.shareRate
    private String remarks;                  // CommissionShareHolder.remarks
    private String closingMonth;             // CommissionShareHolder.closingMonth
    private String registrar;                // CommissionShareHolder.registrar
    private LocalDateTime systemDate;        // CommissionShareHolder.systemDate
    private String modifier;                 // CommissionShareHolder.modifier
    private LocalDateTime modifyDate;        // CommissionShareHolder.modifyDate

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
