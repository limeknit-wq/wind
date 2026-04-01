package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "위험충당금환급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OHChDGHG.Id.class)
public class OHChDGHG {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "적립일자", length = 8)
    private String accumulationDate;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "수수료송금액")
    private Long commissionAmount;

    @Column(name = "위험충당적립액")
    private Long accumulationAlt;

    @Column(name = "적립이자율", precision = 10, scale = 4)
    private BigDecimal accumulationRate;

    @Column(name = "적립이자금액")
    private Long accumulationAmount;

    @Column(name = "적립금환급액")
    private Long accumulation;

    @Column(name = "계좌번호", length = 20)
    private String accountNumber;

    @Column(name = "은행명", length = 30)
    private String bankName;

    @Column(name = "예금주", length = 30)
    private String accountHolder;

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
        private String storeCode;
    }
}