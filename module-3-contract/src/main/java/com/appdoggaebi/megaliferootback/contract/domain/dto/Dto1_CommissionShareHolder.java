package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class Dto1_CommissionShareHolder {

    private Integer contractCode;            // ← CommissionShareHolder.contractCode (수수료공유자.계약코드)
    private String insuranceCompanyCode;     // ← CommissionShareHolder.insuranceCompanyCode (수수료공유자.보험사코드)
    private String policyNumber;             // ← CommissionShareHolder.policyNumber (수수료공유자.증권번호)
    private String employeeCode;             // ← CommissionShareHolder.employeeCode (수수료공유자.사원코드)
    private String shareType;                // ← CommissionShareHolder.shareType (수수료공유자.공유구분)
    private BigDecimal shareRate;            // ← CommissionShareHolder.shareRate (수수료공유자.공유율)
    private String remarks;                  // ← CommissionShareHolder.remarks (수수료공유자.비고)
    private String closingMonth;             // ← CommissionShareHolder.closingMonth (수수료공유자.마감년월)
    private String registrar;                // ← CommissionShareHolder.registrar (수수료공유자.등록자)
    private LocalDateTime systemDate;        // ← CommissionShareHolder.systemDate (수수료공유자.시스템일자)
    private String modifier;                 // ← CommissionShareHolder.modifier (수수료공유자.수정자)
    private LocalDateTime modifyDate;        // ← CommissionShareHolder.modifyDate (수수료공유자.수정일자)

    // enrichment
    private String employeeName;             // ← [enrichment] Employee.employeeName lookup by employeeCode (사원마스터.사원명)
    private String insuranceCompanyName;     // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    private String businessUnitName;         // ← [enrichment] StoreMaster.storeName via Employee.directStore (점포마스터.점포명)
    private String headquartersName;         // ← [enrichment] 조직계층 본부명 (현재 미설정)
    private String subBranchName;            // ← [enrichment] 조직계층 지점명 (현재 미설정)
    private String centerName;               // ← [enrichment] 조직계층 센터명 (현재 미설정)
    private String teamName;                 // ← [enrichment] 조직계층 팀명 (현재 미설정)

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
