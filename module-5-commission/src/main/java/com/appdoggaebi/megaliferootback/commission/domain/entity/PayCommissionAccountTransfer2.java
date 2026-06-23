package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_수수료계좌이체")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionAccountTransfer2.Id.class)
public class PayCommissionAccountTransfer2 {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 8)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "주민번호", length = 20)
    private String residentNumber;

    @Column(name = "은행코드", length = 10)
    private String bankCode;

    @Column(name = "계좌번호", length = 50)
    private String accountNumber;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "실지급액")
    private Long actualPayment;

    @Column(name = "본사보류", length = 1)
    private String colUnnamed;

    @Column(name = "보류사유", length = 200)
    private String holdReason;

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
        private String payment;
        private String employeeCode;
    }
}