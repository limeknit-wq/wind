package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_GUARANTEE_SHORTS_DIVISION_VER3")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrGUARANTEESHORTSDIVISIONVer3.Id.class)
public class BrGUARANTEESHORTSDIVISIONVer3 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "점포장", length = 30)
    private String store;

    @Column(name = "지사장확약서", length = 1)
    private String branchManager;

    @Column(name = "설립승인일", length = 8)
    private String colUnnamed;

    @Column(name = "영업월")
    private Integer colUnnamed2;

    @Column(name = "확정액3분의1")
    private Long col31;

    @Column(name = "산출액3분의1")
    private Long col312;

    @Column(name = "입보총액")
    private Long colUnnamed3;

    @Column(name = "입보율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @Column(name = "과부족3분의1")
    private Long col313;

    @Column(name = "전월수수료")
    private Long previousMonthCommission;

    @Column(name = "전전월수수료")
    private Long twoMonthsAgoPreviousMonthCommission;

    @Column(name = "전전전월수수료")
    private Long PreviousMonthCommission2;

    @Column(name = "직3평균수수료")
    private Long col3Commission;

    @Column(name = "당월예상수수료")
    private Long currentMonthCommission;

    @Column(name = "근저당권")
    private Long colUnnamed4;

    @Column(name = "근저당과부족")
    private Long colUnnamed5;

    @Column(name = "질권설정")
    private Long colUnnamed6;

    @Column(name = "현금예치")
    private Long colUnnamed7;

    @Column(name = "회사주식")
    private Long colUnnamed8;

    @Column(name = "보류금액")
    private Long Amount;

    @Column(name = "위험충당금")
    private Long colUnnamed9;

    @Column(name = "위험충당금환급")
    private Long colUnnamed10;

    @Column(name = "위험충당금잔액")
    private Long colUnnamed11;

    @Column(name = "직3평균수수료20p")
    private Long col3Commission20p;

    @Column(name = "예하지점산출액3분의1")
    private Long SubBranchCode31;

    @Column(name = "예하지점입보총액")
    private Long SubBranchCode;

    @Column(name = "예하지점과부족3분의1")
    private Long SubBranchCode312;

    @Column(name = "예하지점근저당권")
    private Long SubBranchCode2;

    @Column(name = "예하지점근저당과부족")
    private Long SubBranchCode3;

    @Column(name = "예하지점질권설정")
    private Long SubBranchCode4;

    @Column(name = "예하지점현금예치")
    private Long SubBranchCode5;

    @Column(name = "예하지점보류금액")
    private Long SubBranchCodeAmount;

    @Column(name = "예하지점직3평균수수료20p")
    private Long SubBranchCode3Commission20p;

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