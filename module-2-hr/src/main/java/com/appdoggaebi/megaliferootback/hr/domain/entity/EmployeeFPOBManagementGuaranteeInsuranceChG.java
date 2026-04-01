package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_FP입보관리_보증보험청구")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeFPOBManagementGuaranteeInsuranceChG.Id.class)
public class EmployeeFPOBManagementGuaranteeInsuranceChG {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "청구일자", length = 8)
    private String DateValue;

    @Column(name = "가입방식", length = 10)
    private String colUnnamed;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "사서함번호", length = 30)
    private String Number;

    @Column(name = "보험시작일", length = 8)
    private String insurance;

    @Column(name = "보험종료일", length = 8)
    private String insurance2;

    @Column(name = "계약시작일", length = 8)
    private String contract;

    @Column(name = "계약종료일", length = 8)
    private String contract2;

    @Column(name = "청구금액")
    private Long claimAmount;

    @Column(name = "지급금액")
    private Long paymentAmount2;

    @Column(name = "보상완료일", length = 8)
    private String colUnnamed2;

    @Column(name = "비고1", length = 200)
    private String remarks1;

    @Column(name = "최초발생년월", length = 6)
    private String colUnnamed3;

    @Column(name = "미환수금액")
    private Long unrecoveredAmount;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String policyNumber;
        private Long serialNumber;
    }
}