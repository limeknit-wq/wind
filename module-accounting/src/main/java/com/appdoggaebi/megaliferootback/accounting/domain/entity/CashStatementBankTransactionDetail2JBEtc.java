package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "시재표_은행거래내역_증빙기타")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CashStatementBankTransactionDetail2JBEtc.Id.class)
public class CashStatementBankTransactionDetail2JBEtc {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "은행거래내역_일련번호")
    private Long bankTransactionDetail2_SerialNumber;

    @Column(name = "증빙명칭", length = 100)
    private String Name;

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
        private Long serialNumber;
        private Long bankTransactionDetail2_SerialNumber;
    }
}