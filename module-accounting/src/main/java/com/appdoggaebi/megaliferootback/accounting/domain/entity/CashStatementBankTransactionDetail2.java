package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "시재표_은행거래내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CashStatementBankTransactionDetail2 {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "시재년월", length = 6)
    private String colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "통장코드", length = 10)
    private String Code;

    @Column(name = "계정과목", length = 10)
    private String colUnnamed2;

    @Column(name = "거래일시", length = 30)
    private String transaction;

    @Column(name = "출금액")
    private Long Amount;

    @Column(name = "입금액")
    private Long Amount2;

    @Column(name = "잔액")
    private Long colUnnamed3;

    @Column(name = "의뢰인", length = 100)
    private String colUnnamed4;

    @Column(name = "상대계좌번호", length = 50)
    private String AccountNumber;

    @Column(name = "상대은행", length = 30)
    private String Bank;

    @Column(name = "거래구분", length = 50)
    private String transactionCategory;

    @Column(name = "내용", length = 200)
    private String content;

    @Column(name = "증빙", length = 10)
    private String colUnnamed5;

    @Column(name = "거래처명", length = 100)
    private String transactionName;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일URL", length = 200)
    private String URL;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}