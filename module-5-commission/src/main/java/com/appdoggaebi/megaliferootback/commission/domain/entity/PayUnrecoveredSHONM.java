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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_미환수_상환안내문")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayUnrecoveredSHONM.Id.class)
public class PayUnrecoveredSHONM {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "문서번호", length = 12)
    private String document2Number;

    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "귀속년도", length = 4)
    private String Year;

    @Column(name = "정산기준년월", length = 6)
    private String settlementBaseMonth;

    @Column(name = "요청금액")
    private Long Amount;

    @Column(name = "상환기한", length = 8)
    private String colUnnamed;

    @Column(name = "발송일자", length = 8)
    private String DateValue;

    @Column(name = "발송방식", length = 3)
    private String colUnnamed2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private Long serialNumber;
        private String document2Number;
    }
}