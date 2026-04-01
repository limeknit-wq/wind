package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_가상계좌수금현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskGSAccountSGStatus2.Id.class)
public class RiskGSAccountSGStatus2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "최종납입월도", length = 6)
    private String lastPaymentMonth;

    @Column(name = "수금설계사코드", length = 20)
    private String Code;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "보험사지점명", length = 50)
    private String insuranceCompanySubBranchName;

    @Column(name = "보험사수금설계사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "계약일", length = 8)
    private String contract;

    @Column(name = "월납보험료")
    private Long Premium;

    @Column(name = "전산등록납입방법", length = 10)
    private String RegistrationPaymentMethod;

    @Column(name = "실제납입방법", length = 10)
    private String PaymentMethod;

    @Column(name = "입금자명", length = 100)
    private String Name;

    @Column(name = "입금일", length = 8)
    private String colUnnamed;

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
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long serialNumber;
    }
}