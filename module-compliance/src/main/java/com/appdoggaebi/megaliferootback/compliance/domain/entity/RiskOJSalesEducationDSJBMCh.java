package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_완전판매교육대상자_비매칭")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskOJSalesEducationDSJBMCh.Id.class)
public class RiskOJSalesEducationDSJBMCh {

    @jakarta.persistence.Id
    @Column(name = "대상년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "협회고유번호", length = 30)
    private String associationUniqueNumber;

    @jakarta.persistence.Id
    @Column(name = "매칭여부", length = 2)
    private String Yn;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "생보대상건수")
    private Integer Count;

    @Column(name = "손보대상건수")
    private Integer Count2;

    @Column(name = "생보불판건수")
    private Integer Count3;

    @Column(name = "손보불판건수")
    private Integer Count4;

    @Column(name = "생보불판율", precision = 18, scale = 2)
    private BigDecimal Rate;

    @Column(name = "손보불판율", precision = 18, scale = 2)
    private BigDecimal Rate2;

    @Column(name = "교육이수시작일", length = 8)
    private String educationCompletion;

    @Column(name = "교육이수종료일", length = 8)
    private String educationCompletion2;

    @Column(name = "교육이수기간", length = 30)
    private String educationCompletion3;

    @Column(name = "교육이수일자", length = 8)
    private String educationCompletionDateValue;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Year;
        private String associationUniqueNumber;
        private String Yn;
    }
}