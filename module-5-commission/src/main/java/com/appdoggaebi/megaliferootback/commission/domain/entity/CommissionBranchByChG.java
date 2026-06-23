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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료지사별출금")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionBranchByChG.Id.class)
public class CommissionBranchByChG {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "지급차수", length = 3)
    private String payment;

    @Column(name = "출금일자", length = 10)
    private String DateValue;

    @Column(name = "총수수료")
    private Long Commission;

    @Column(name = "비례율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @Column(name = "비례금액")
    private Long Amount;

    @Column(name = "자본적립율", precision = 10, scale = 4)
    private BigDecimal AccumulationRate;

    @Column(name = "자본적립금액")
    private Long AccumulationAmount;

    @Column(name = "위험충당율", precision = 10, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "위험충당금액")
    private Long Amount2;

    @Column(name = "위험충당율2", precision = 10, scale = 4)
    private BigDecimal Rate22;

    @Column(name = "위험충당금액2")
    private Long Amount22;

    @Column(name = "배출금액")
    private Long Amount3;

    @Column(name = "세금율", precision = 10, scale = 4)
    private BigDecimal taxRate;

    @Column(name = "세금")
    private Long tax;

    @Column(name = "본사운영경비")
    private Long colUnnamed;

    @Column(name = "전산운영비")
    private Long colUnnamed2;

    @Column(name = "지사경비")
    private Long branchCode;

    @Column(name = "기타공제1")
    private Long etcDeduction1;

    @Column(name = "기타공제2")
    private Long etcDeduction2;

    @Column(name = "차입금이자율", precision = 10, scale = 4)
    private BigDecimal Rate3;

    @Column(name = "차입금이자")
    private Long colUnnamed3;

    @Column(name = "점포평가공제비율", precision = 10, scale = 4)
    private BigDecimal storeDeductionRate;

    @Column(name = "점포평가공제금액")
    private Long storeDeductionAmount;

    @Column(name = "보낸돈")
    private Long colUnnamed4;

    @Column(name = "적립금합계")
    private Long accumulationTotal;

    @Column(name = "송금확정여부", length = 1)
    private String Yn;

    @Column(name = "계좌번호", length = 100)
    private String accountNumber;

    @Column(name = "예금주", length = 30)
    private String accountHolder;

    @Column(name = "은행명", length = 30)
    private String bankName;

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
        private String payment;
    }
}