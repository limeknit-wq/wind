package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사손익_시책")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchProfitLossSCh.Id.class)
public class BranchProfitLossSCh {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "시책총금액")
    private Long Amount;

    @Column(name = "지사시상")
    private Long branchCode2;

    @Column(name = "지사수령액")
    private Long branchCode3;

    @Column(name = "지점지급율", precision = 6, scale = 2)
    private BigDecimal subBranchCodePaymentRate;

    @Column(name = "지점수령액")
    private Long subBranchCode2;

    @Column(name = "지역시상")
    private Long colUnnamed;

    @Column(name = "FP시상")
    private Long fP;

    @Column(name = "지점지급총액")
    private Long subBranchCodePayment;

    @Column(name = "기지급액")
    private Long PaymentAmount;

    @Column(name = "최종지급액")
    private Long PaymentAmount2;

    @Column(name = "비고", length = 500)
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
        private String branchCode;
        private String subBranchCode;
    }
}