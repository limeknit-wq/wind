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
@Table(name = "마감마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ClosingMaster.Id.class)
public class ClosingMaster {

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 6)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "계약마감", columnDefinition = "char(1)")
    private String contractClosing;

    @Column(name = "예외처리마감", columnDefinition = "char(1)")
    private String exceptionProcessingClosing;

    @Column(name = "지급규정마감", columnDefinition = "char(1)")
    private String paymentRuleClosing;

    @Column(name = "수입수수료오픈일", columnDefinition = "char(8)")
    private String Commission;

    @Column(name = "급여조직오픈일", columnDefinition = "char(8)")
    private String salaryOrganization;

    @Column(name = "급여개인오픈일", columnDefinition = "char(8)")
    private String salary;

    @Column(name = "위험예치적립율마감", length = 1)
    private String AccumulationRateClosing;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "작업자", length = 10)
    private String worker;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingMonth;
        private String headquartersCode;
    }
}