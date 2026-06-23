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
@Table(name = "수수료지급규정_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionPaymentRuleMegaF.Id.class)
public class CommissionPaymentRuleMegaF {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "직급", length = 20)
    private String positionGrade;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "지급타입", length = 10)
    private String payment;

    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "회차1", precision = 18, scale = 3)
    private BigDecimal installment1;

    @Column(name = "회차2", precision = 18, scale = 3)
    private BigDecimal installment2;

    @Column(name = "회차3", precision = 18, scale = 3)
    private BigDecimal installment3;

    @Column(name = "회차4", precision = 18, scale = 3)
    private BigDecimal installment4;

    @Column(name = "회차5", precision = 18, scale = 3)
    private BigDecimal installment5;

    @Column(name = "회차6", precision = 18, scale = 3)
    private BigDecimal installment6;

    @Column(name = "회차7", precision = 18, scale = 3)
    private BigDecimal installment7;

    @Column(name = "회차8", precision = 18, scale = 3)
    private BigDecimal installment8;

    @Column(name = "회차9", precision = 18, scale = 3)
    private BigDecimal installment9;

    @Column(name = "회차10", precision = 18, scale = 3)
    private BigDecimal installment10;

    @Column(name = "회차11", precision = 18, scale = 3)
    private BigDecimal installment11;

    @Column(name = "회차12", precision = 18, scale = 3)
    private BigDecimal installment12;

    @Column(name = "회차13", precision = 18, scale = 3)
    private BigDecimal installment13;

    @Column(name = "회차14", precision = 18, scale = 3)
    private BigDecimal installment14;

    @Column(name = "회차15", precision = 18, scale = 3)
    private BigDecimal installment15;

    @Column(name = "회차16", precision = 18, scale = 3)
    private BigDecimal installment16;

    @Column(name = "회차17", precision = 18, scale = 3)
    private BigDecimal installment17;

    @Column(name = "회차18", precision = 18, scale = 3)
    private BigDecimal installment18;

    @Column(name = "회차19", precision = 18, scale = 3)
    private BigDecimal installment19;

    @Column(name = "회차20", precision = 18, scale = 3)
    private BigDecimal installment20;

    @Column(name = "회차21", precision = 18, scale = 3)
    private BigDecimal installment21;

    @Column(name = "회차22", precision = 18, scale = 3)
    private BigDecimal installment22;

    @Column(name = "회차23", precision = 18, scale = 3)
    private BigDecimal installment23;

    @Column(name = "회차24", precision = 18, scale = 3)
    private BigDecimal installment24;

    @Column(name = "회차25", precision = 18, scale = 3)
    private BigDecimal installment25;

    @Column(name = "회차26", precision = 18, scale = 3)
    private BigDecimal installment26;

    @Column(name = "회차27", precision = 18, scale = 3)
    private BigDecimal installment27;

    @Column(name = "회차28", precision = 18, scale = 3)
    private BigDecimal installment28;

    @Column(name = "회차29", precision = 18, scale = 3)
    private BigDecimal installment29;

    @Column(name = "회차30", precision = 18, scale = 3)
    private BigDecimal installment30;

    @Column(name = "회차31", precision = 18, scale = 3)
    private BigDecimal installment31;

    @Column(name = "회차32", precision = 18, scale = 3)
    private BigDecimal installment32;

    @Column(name = "회차33", precision = 18, scale = 3)
    private BigDecimal installment33;

    @Column(name = "회차34", precision = 18, scale = 3)
    private BigDecimal installment34;

    @Column(name = "회차35", precision = 18, scale = 3)
    private BigDecimal installment35;

    @Column(name = "회차36", precision = 18, scale = 3)
    private BigDecimal installment36;

    @Column(name = "회차37", precision = 18, scale = 3)
    private BigDecimal installment37;

    @Column(name = "회차38", precision = 18, scale = 3)
    private BigDecimal installment38;

    @Column(name = "회차39", precision = 18, scale = 3)
    private BigDecimal installment39;

    @Column(name = "회차40", precision = 18, scale = 3)
    private BigDecimal installment40;

    @Column(name = "회차41", precision = 18, scale = 3)
    private BigDecimal installment41;

    @Column(name = "회차42", precision = 18, scale = 3)
    private BigDecimal installment42;

    @Column(name = "회차43", precision = 18, scale = 3)
    private BigDecimal installment43;

    @Column(name = "회차44", precision = 18, scale = 3)
    private BigDecimal installment44;

    @Column(name = "회차45", precision = 18, scale = 3)
    private BigDecimal installment45;

    @Column(name = "회차46", precision = 18, scale = 3)
    private BigDecimal installment46;

    @Column(name = "회차47", precision = 18, scale = 3)
    private BigDecimal installment47;

    @Column(name = "회차48", precision = 18, scale = 3)
    private BigDecimal installment48;

    @Column(name = "회차49", precision = 18, scale = 3)
    private BigDecimal installment49;

    @Column(name = "회차50", precision = 18, scale = 3)
    private BigDecimal installment50;

    @Column(name = "회차51", precision = 18, scale = 3)
    private BigDecimal installment51;

    @Column(name = "회차52", precision = 18, scale = 3)
    private BigDecimal installment52;

    @Column(name = "회차53", precision = 18, scale = 3)
    private BigDecimal installment53;

    @Column(name = "회차54", precision = 18, scale = 3)
    private BigDecimal installment54;

    @Column(name = "회차55", precision = 18, scale = 3)
    private BigDecimal installment55;

    @Column(name = "회차56", precision = 18, scale = 3)
    private BigDecimal installment56;

    @Column(name = "회차57", precision = 18, scale = 3)
    private BigDecimal installment57;

    @Column(name = "회차58", precision = 18, scale = 3)
    private BigDecimal installment58;

    @Column(name = "회차59", precision = 18, scale = 3)
    private BigDecimal installment59;

    @Column(name = "회차60", precision = 18, scale = 3)
    private BigDecimal installment60;

    @Column(name = "등록사원코드", length = 15)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 15)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private String insuranceCompanyCode;
        private String productType;
        private String positionGrade;
        private String startDate;
        private String endDate;
        private String payment;
    }
}