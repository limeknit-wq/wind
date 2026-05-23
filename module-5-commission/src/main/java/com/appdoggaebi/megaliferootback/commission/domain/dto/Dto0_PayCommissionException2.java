package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 예외처리(기타지급,공제) DTO — Pay_수수료_예외처리2 테이블 기준
 */
@Data
public class Dto0_PayCommissionException2 {

    private String performanceMonth;          // 업적년월
    private Long serialNumber;                // 일련번호
    private String exceptionType;             // 예외처리구분
    private String registerEmployeeCode;      // 등록사원코드
    private String branchManagerCode;         // 지사장코드
    private String collectionEmployee;        // 수금사원
    private Long paymentAmount;               // 지급액
    private Long deductionAmount;             // 공제액
    private String taxBaseYn;                 // 과표여부
    private String paymentDeductionItem;      // 지급_공제항목
    private String remarks;                   // 비고
    private String policyNumber;              // 증권번호
    private String insuranceCompanyCode;      // 보험사코드
    private String insuranceCompanyName;      // 보험사명
    private String headquartersCode;          // 본부코드
    private String branchCode;                // 지사코드
    private String subBranchCode;             // 지점코드
    private String centerCode;                // 센터코드
    private String teamCode;                  // 팀코드
    private LocalDateTime registerDate;       // 등록일자
    private LocalDateTime modifyDate;         // 수정일자

    public Dto0_PayCommissionException2(PayCommissionException2 entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.serialNumber = entity.getSerialNumber();
        this.exceptionType = entity.getExceptionType();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.branchManagerCode = entity.getBranchManagerCode();
        this.collectionEmployee = entity.getCollectionEmployee();
        this.paymentAmount = entity.getPaymentAmount();
        this.deductionAmount = entity.getDeductionAmount();
        this.taxBaseYn = entity.getTaxBaseYn();
        this.paymentDeductionItem = entity.getPaymentDeductionItem();
        this.remarks = entity.getRemarks();
        this.policyNumber = entity.getPolicyNumber();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.insuranceCompanyName = entity.getInsuranceCompanyName();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.centerCode = entity.getCenterCode();
        this.teamCode = entity.getTeamCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyDate = entity.getModifyDate();
    }
}
