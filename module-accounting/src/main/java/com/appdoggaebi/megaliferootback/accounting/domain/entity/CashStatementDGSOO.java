package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "시재표_당기순이익")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CashStatementDGSOO.Id.class)
public class CashStatementDGSOO {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "이전자금")
    private Long colUnnamed;

    @Column(name = "현금시상")
    private Long colUnnamed2;

    @Column(name = "물품")
    private Long colUnnamed3;

    @Column(name = "사업소득")
    private Long business;

    @Column(name = "사업소득_비율", precision = 18, scale = 1)
    private BigDecimal business_Rate;

    @Column(name = "근로소득")
    private Long colUnnamed4;

    @Column(name = "근로소득_비율", precision = 18, scale = 1)
    private BigDecimal Rate;

    @Column(name = "판매관리비")
    private Long salesManagement;

    @Column(name = "판매관리비_비율", precision = 18, scale = 1)
    private BigDecimal salesManagement_Rate;

    @Column(name = "영업외손익")
    private Long ProfitLoss2;

    @Column(name = "당기순이익")
    private Long colUnnamed5;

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
        private String performanceMonth;
        private String storeCode;
    }
}