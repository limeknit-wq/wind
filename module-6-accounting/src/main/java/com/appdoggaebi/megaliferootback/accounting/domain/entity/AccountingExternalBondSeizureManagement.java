package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "경리_외부채권압류관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AccountingExternalBondSeizureManagement.Id.class)
public class AccountingExternalBondSeizureManagement {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사건번호", length = 30)
    private String caseNumber;

    @jakarta.persistence.Id
    @Column(name = "압류일련번호")
    private Integer seizureSerialNumber;

    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @Column(name = "청구금액")
    private Long claimAmount;

    @Column(name = "압류상태", length = 3)
    private String seizureStatus;

    @Column(name = "압류구분", length = 3)
    private String seizureType;

    @Column(name = "월정액대상액")
    private Long monthlyFixedTargetAmount;

    @Column(name = "당월차인지급액")
    private Long currentMonthDeductPayment;

    @Column(name = "압류누계")
    private Long seizureCumulative;

    @Column(name = "압류잔액")
    private Long seizureBalance;

    @Column(name = "해제일자", length = 8)
    private String releaseDate;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "지급금액")
    private Long paymentAmount2;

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
        private String baseMonth;
        private String employeeCode;
        private String caseNumber;
        private Integer seizureSerialNumber;
    }
}