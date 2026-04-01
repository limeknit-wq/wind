package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "위험충당금반환")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OHChDGBH.Id.class)
public class OHChDGBH {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "위험충당금I_적립월", length = 6)
    private String I_Accumulation;

    @Column(name = "위험충당금I_적립액")
    private Long I_Accumulation2;

    @Column(name = "위험충당금II_적립월", length = 6)
    private String II_Accumulation;

    @Column(name = "위험충당금II_적립액")
    private Long II_Accumulation2;

    @Column(name = "위험충당지급이자율", precision = 10, scale = 4)
    private BigDecimal PaymentRate;

    @Column(name = "추가지급이자액")
    private Long paymentAlt;

    @Column(name = "반환액")
    private Long colUnnamed;

    @Column(name = "원천세액")
    private Long withholding;

    @Column(name = "실송금액")
    private Long Amount;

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
        private String payment;
        private String storeCode;
    }
}