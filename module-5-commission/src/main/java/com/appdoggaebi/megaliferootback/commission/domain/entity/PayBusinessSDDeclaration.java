package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_사업소득신고")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayBusinessSDDeclaration {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "지급년월", length = 8)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "지급년월일", length = 8)
    private String payment2;

    @Column(name = "소득자명", length = 50)
    private String Name;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "내외국인", length = 10)
    private String colUnnamed;

    @Column(name = "주민번호", length = 20)
    private String residentNumber;

    @Column(name = "세율", length = 15)
    private String Rate;

    @Column(name = "소득액")
    private Long colUnnamed2;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "지방소득세")
    private Long incomeTaxAlt;

    @Column(name = "차인지급액")
    private Long PaymentAmount;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}