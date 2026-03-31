package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료직급코드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionPositionCode {

    @Id
    @Column(name = "수수료직급코드")
    private Integer commissionPositionCode;

    @Column(name = "수수료직급명", length = 50)
    private String commissionPositionName;

    @Column(name = "직급코드", length = 5)
    private String positionCode;

    @Column(name = "예외구분", length = 1)
    private String exceptionType;

    @Column(name = "생보초회지급율", precision = 18, scale = 3)
    private BigDecimal lifeFirstPayRate;

    @Column(name = "생보일차년지급율", precision = 18, scale = 3)
    private BigDecimal lifeFirstYearPayRate;

    @Column(name = "생보이차년지급율", precision = 18, scale = 3)
    private BigDecimal lifeSecondYearPayRate;

    @Column(name = "생보삼차년지급율", precision = 18, scale = 3)
    private BigDecimal lifeThirdYearPayRate;

    @Column(name = "생보OV지급율", precision = 18, scale = 3)
    private BigDecimal lifeOvPayRate;

    @Column(name = "손보초회지급율", precision = 18, scale = 3)
    private BigDecimal nonLifeFirstPayRate;

    @Column(name = "손보유지지급율", precision = 18, scale = 3)
    private BigDecimal nonLifeMaintenancePayRate;

    @Column(name = "손보자동차지급율", precision = 18, scale = 3)
    private BigDecimal nonLifeAutoPayRate;

    @Column(name = "손보OV지급율", precision = 18, scale = 3)
    private BigDecimal nonLifeOvPayRate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;
}
