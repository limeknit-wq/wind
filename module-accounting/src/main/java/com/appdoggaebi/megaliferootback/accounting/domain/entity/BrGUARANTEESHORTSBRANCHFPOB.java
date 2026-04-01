package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "BR_GUARANTEE_SHORTS_BRANCH_FP입보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrGUARANTEESHORTSBRANCHFPOB.Id.class)
public class BrGUARANTEESHORTSBRANCHFPOB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "본점여부", length = 1)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "영업월")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "확정액3분의1")
    private Long col31;

    @jakarta.persistence.Id
    @Column(name = "산출액3분의1")
    private Long col312;

    @jakarta.persistence.Id
    @Column(name = "입보총액")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "입보율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "과부족3분의1")
    private Long col313;

    @jakarta.persistence.Id
    @Column(name = "전월수수료")
    private Long previousMonthCommission;

    @jakarta.persistence.Id
    @Column(name = "전전월수수료")
    private Long twoMonthsAgoPreviousMonthCommission;

    @jakarta.persistence.Id
    @Column(name = "전전전월수수료")
    private Long PreviousMonthCommission2;

    @jakarta.persistence.Id
    @Column(name = "직3평균수수료")
    private Long col3Commission;

    @jakarta.persistence.Id
    @Column(name = "당월예상수수료")
    private Long currentMonthCommission;

    @jakarta.persistence.Id
    @Column(name = "최고수수료금액")
    private Long CommissionAmount;

    @jakarta.persistence.Id
    @Column(name = "근저당권")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "근저당과부족")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "질권설정")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "현금예치")
    private Long colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "회사주식")
    private Long colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "미지급총액")
    private Long Payment;

    @jakarta.persistence.Id
    @Column(name = "위험충당금")
    private Long colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "위험충당금환급")
    private Long colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "위험충당금잔액")
    private Long colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "직3평균수수료20p")
    private Long col3Commission20p;

    @jakarta.persistence.Id
    @Column(name = "협회등록지점담보합계")
    private Long RegistrationSubBranchCodeTotal;

    @jakarta.persistence.Id
    @Column(name = "협회미등록지점담보합계")
    private Long RegistrationSubBranchCodeTotal2;

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "점포장", length = 30)
    private String store;

    @Column(name = "지사장확약서", length = 1)
    private String branchManager;

    @Column(name = "설립승인일", length = 8)
    private String colUnnamed11;

    @Column(name = "최고수수료년월", length = 6)
    private String Commission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private String Yn;
        private Integer colUnnamed;
        private Long col31;
        private Long col312;
        private Long colUnnamed2;
        private BigDecimal Rate;
        private Long col313;
        private Long previousMonthCommission;
        private Long twoMonthsAgoPreviousMonthCommission;
        private Long PreviousMonthCommission2;
        private Long col3Commission;
        private Long currentMonthCommission;
        private Long CommissionAmount;
        private Long colUnnamed3;
        private Long colUnnamed4;
        private Long colUnnamed5;
        private Long colUnnamed6;
        private Long colUnnamed7;
        private Long Payment;
        private Long colUnnamed8;
        private Long colUnnamed9;
        private Long colUnnamed10;
        private Long col3Commission20p;
        private Long RegistrationSubBranchCodeTotal;
        private Long RegistrationSubBranchCodeTotal2;
    }
}