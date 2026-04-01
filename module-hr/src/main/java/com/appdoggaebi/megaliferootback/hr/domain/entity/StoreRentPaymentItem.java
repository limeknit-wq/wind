package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_임대료_지급항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreRentPaymentItem.Id.class)
public class StoreRentPaymentItem {

    @jakarta.persistence.Id
    @Column(name = "지급항목_일련번호")
    private Integer paymentItem_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "임대료_일련번호")
    private Integer rent_SerialNumber;

    @Column(name = "지급항목_귀속월", length = 2)
    private String paymentItem;

    @Column(name = "지급항목_코드", length = 2)
    private String paymentItem_Code;

    @Column(name = "지급항목_비용")
    private Long paymentItem_Expense;

    @Column(name = "지급항목_월납입일", length = 2)
    private String paymentItem2;

    @Column(name = "지급항목_실납입일", length = 10)
    private String paymentItem3;

    @Column(name = "지급항목_은행코드", length = 4)
    private String paymentItem_BankCode;

    @Column(name = "지급항목_계좌번호", length = 200)
    private String paymentItem_AccountNumber;

    @Column(name = "지급항목_예금주", length = 50)
    private String paymentItem_AccountHolder;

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
        private Integer paymentItem_SerialNumber;
        private Integer rent_SerialNumber;
    }
}