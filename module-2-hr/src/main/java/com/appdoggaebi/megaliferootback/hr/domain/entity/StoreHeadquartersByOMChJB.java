package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_본부별업무추진비")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreHeadquartersByOMChJB {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "출금일자", length = 8)
    private String DateValue;

    @Column(name = "총수수료")
    private Long Commission;

    @Column(name = "정산기준총수수료율", precision = 10, scale = 4)
    private BigDecimal settlementStandardCommissionRate;

    @Column(name = "정산기준총수수료")
    private Long settlementStandardCommission;

    @Column(name = "공제후_업무추진대상액")
    private Long deduction;

    @Column(name = "업무추진비비례_비율", precision = 5, scale = 2)
    private BigDecimal Rate;

    @Column(name = "업무추진비비례_세전")
    private Long colUnnamed;

    @Column(name = "세금")
    private Long tax;

    @Column(name = "업무추진비비례_세후")
    private Long colUnnamed2;

    @Column(name = "업무추진비_기본")
    private Long colUnnamed3;

    @Column(name = "업무추진비_송금액")
    private Long Amount;

    @Column(name = "계좌", length = 50)
    private String account;

    @Column(name = "은행", length = 50)
    private String bank;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}