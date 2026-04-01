package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "시재표_기타거래내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CashStatementEtcTransactionDetail2 {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "결재년월", length = 6)
    private String colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사용일자", length = 8)
    private String DateValue;

    @Column(name = "계정과목", length = 10)
    private String colUnnamed2;

    @Column(name = "거래처명", length = 100)
    private String transactionName;

    @Column(name = "사용금액")
    private Long Amount;

    @Column(name = "적요", length = 200)
    private String colUnnamed3;

    @Column(name = "카드번호", length = 20)
    private String Number;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}