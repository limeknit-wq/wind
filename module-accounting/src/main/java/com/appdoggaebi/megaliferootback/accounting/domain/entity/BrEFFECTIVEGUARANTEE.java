package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_EFFECTIVE_GUARANTEE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrEFFECTIVEGUARANTEE.Id.class)
public class BrEFFECTIVEGUARANTEE {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "유효담보코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "직책", length = 10)
    private String colUnnamed;

    @Column(name = "채무자", length = 30)
    private String colUnnamed2;

    @Column(name = "매매년월", length = 6)
    private String colUnnamed3;

    @Column(name = "매매금액")
    private Long Amount;

    @Column(name = "거래년월", length = 6)
    private String transaction;

    @Column(name = "거래금액")
    private Long transactionAmount;

    @Column(name = "담보내용", columnDefinition = "nvarchar(max)")
    private String Content;

    @Column(name = "담보액")
    private Long colUnnamed4;

    @Column(name = "담보기간", length = 10)
    private String colUnnamed5;

    @Column(name = "담보시작일", length = 8)
    private String colUnnamed6;

    @Column(name = "담보종료일", length = 8)
    private String InsuranceType;

    @Column(name = "종료예고일", length = 8)
    private String colUnnamed7;

    @Column(name = "담보종료여부", length = 1)
    private String InsuranceTypeYn;

    @Column(name = "담보물소유자", length = 10)
    private String colUnnamed8;

    @Column(name = "담보유형", length = 10)
    private String Retention;

    @Column(name = "설정자", length = 50)
    private String colUnnamed9;

    @Column(name = "담보순위")
    private Integer colUnnamed10;

    @Column(name = "선순위설정금액")
    private Long Amount2;

    @Column(name = "담보목적", length = 10)
    private String colUnnamed11;

    @Column(name = "매매환산가")
    private Long Conversion;

    @Column(name = "거래환산가")
    private Long transactionConversion;

    @Column(name = "담보가치_담보여력_싯가액")
    private Long colUnnamed12;

    @Column(name = "담보가치_담보여력_선순위액")
    private Long colUnnamed13;

    @Column(name = "담보가치_담보여력_담보여력액")
    private Long colUnnamed14;

    @Column(name = "담보가치_과부족_당사담보액")
    private Long colUnnamed15;

    @Column(name = "담보가치_과부족_과부족액")
    private Long colUnnamed16;

    @Column(name = "공동채무자사실확인서", length = 50)
    private String colUnnamed17;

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
        private String storeCode;
        private String Code;
        private Long serialNumber;
    }
}