package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사손익_수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchProfitLossCommission.Id.class)
public class BranchProfitLossCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "본사수령수수료")
    private Long Commission;

    @Column(name = "지사수령수수료")
    private Long branchCodeCommission;

    @Column(name = "지사자동차수수료")
    private Long branchCodeAutoCommission;

    @Column(name = "지사소계")
    private Long branchCode2;

    @Column(name = "지점공제율", precision = 18, scale = 3)
    private BigDecimal subBranchCodeDeductionRate;

    @Column(name = "지점공제액")
    private Long subBranchCodeDeductionAmount;

    @Column(name = "지점기본공제액")
    private Long subBranchCodeDeductionAmount2;

    @Column(name = "지점공제소계")
    private Long subBranchCodeDeduction;

    @Column(name = "지점지급액")
    private Long subBranchCodePaymentAmount;

    @Column(name = "기타경비1")
    private Long etc1;

    @Column(name = "추가경비1")
    private Long col1;

    @Column(name = "세후금액")
    private Long Amount;

    @Column(name = "기타경비2")
    private Long etc2;

    @Column(name = "추가경비2")
    private Long col2;

    @Column(name = "최종지급수수료")
    private Long PaidCommission;

    @Column(name = "임차")
    private Long colUnnamed;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "등록사원코드", length = 50)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 50)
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