package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_선지급상환등록_이자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchDeductionAdvancePaymentSHRegistrationOJ.Id.class)
public class BranchDeductionAdvancePaymentSHRegistrationOJ {

    @jakarta.persistence.Id
    @Column(name = "관리번호", length = 10)
    private String managementNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "차입상환일", length = 8)
    private String colUnnamed;

    @Column(name = "상환")
    private Long colUnnamed2;

    @Column(name = "이자")
    private Long colUnnamed3;

    @Column(name = "상환잔액")
    private Long colUnnamed4;

    @Column(name = "금월공제액")
    private Long DeductionAmount;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "비고", length = 200)
    private String remarks;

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
        private String managementNumber;
        private Long serialNumber;
    }
}