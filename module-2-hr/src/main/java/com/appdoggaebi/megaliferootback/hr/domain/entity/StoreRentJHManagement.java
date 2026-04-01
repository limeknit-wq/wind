package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_임대료_집행관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreRentJHManagement.Id.class)
public class StoreRentJHManagement {

    @jakarta.persistence.Id
    @Column(name = "집행년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "임대료_일련번호")
    private Integer rent_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "대표점포코드", length = 10)
    private String StoreCode;

    @jakarta.persistence.Id
    @Column(name = "지급항목", length = 2)
    private String paymentItem;

    @Column(name = "집행여부", length = 1)
    private String Yn;

    @Column(name = "실지급일자", length = 8)
    private String PaymentDate2;

    @Column(name = "지급금액")
    private Long paymentAmount2;

    @Column(name = "비고", length = 500)
    private String remarks;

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
        private String colUnnamed;
        private Integer rent_SerialNumber;
        private String StoreCode;
        private String paymentItem;
    }
}