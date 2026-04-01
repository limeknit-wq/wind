package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_선지급등록")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BranchDeductionAdvancePaymentRegistration {

    @Id
    @Column(name = "관리번호", length = 10)
    private String managementNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "차입기준일", length = 8)
    private String Standard;

    @Column(name = "차입원금")
    private Long colUnnamed;

    @Column(name = "차입이율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @Column(name = "상환잔액")
    private Long colUnnamed2;

    @Column(name = "최종상환일", length = 8)
    private String colUnnamed3;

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

}