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
@Table(name = "FAV5_OV_PAYHIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5OvPAYHIS.Id.class)
public class Fav5OvPAYHIS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "수수료항목코드", length = 10)
    private String commissionItemCode;

    @jakarta.persistence.Id
    @Column(name = "사원번호", length = 10)
    private String employeeNumber;

    @jakarta.persistence.Id
    @Column(name = "기여자번호", length = 10)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "환산수정P")
    private Long conversionP;

    @Column(name = "K율", precision = 10, scale = 4)
    private BigDecimal kRate;

    @Column(name = "K환산")
    private Long kConversion;

    @Column(name = "등급타입", length = 10)
    private String grade;

    @Column(name = "지급율", precision = 10, scale = 4)
    private BigDecimal paymentRate;

    @Column(name = "지급금액")
    private Long paymentAmount2;

    @Column(name = "K환산조직합")
    private Long kConversionOrganization;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private String commissionItemCode;
        private String employeeNumber;
        private String Number;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Integer installment;
        private String contractStatus;
    }
}