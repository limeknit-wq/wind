package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사손익_손익")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchProfitLossProfitLoss2.Id.class)
public class BranchProfitLossProfitLoss2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "본사수령액")
    private Long colUnnamed;

    @Column(name = "지점지급액")
    private Long subBranchCodePaymentAmount;

    @Column(name = "수수료지점공제액")
    private Long commissionSubBranchCodeDeductionAmount;

    @Column(name = "시책차익")
    private Long colUnnamed2;

    @Column(name = "수입총액")
    private Long colUnnamed3;

    @Column(name = "fp수수료")
    private Long fpCommission;

    @Column(name = "fp시책수수료")
    private Long fpCommission2;

    @Column(name = "fp자동차")
    private Long fpAuto;

    @Column(name = "기타경비1")
    private Long etc1;

    @Column(name = "지급총계")
    private Long payment;

    @Column(name = "지점1차수익")
    private Long subBranchCode1;

    @Column(name = "세후지급액")
    private Long afterTaxPayment;

    @Column(name = "기타경비2")
    private Long etc2;

    @Column(name = "최종수익")
    private Long colUnnamed4;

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