package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_기본공제내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchDeductionGBDeductionDetail2.Id.class)
public class BranchDeductionGBDeductionDetail2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "총지급액")
    private Long PaymentAmount;

    @Column(name = "생보액")
    private Long colUnnamed;

    @Column(name = "손보액")
    private Long colUnnamed2;

    @Column(name = "자동차")
    private Long auto;

    @Column(name = "기준수수료")
    private Long standardCommission;

    @Column(name = "본점공제액")
    private Long DeductionAmount;

    @Column(name = "지점공제액")
    private Long subBranchCodeDeductionAmount;

    @Column(name = "공제계")
    private Long deduction;

    @Column(name = "비고", length = 100)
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
        private String performanceMonth;
        private String storeCode;
    }
}