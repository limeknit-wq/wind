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
@Table(name = "수수료공유자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionShareHolder.Id.class)
public class CommissionShareHolder {

    @jakarta.persistence.Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @Column(name = "공유구분", length = 20)
    private String shareType;

    @Column(name = "공유율", precision = 5, scale = 2)
    private BigDecimal shareRate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "마감년월", length = 8)
    private String closingMonth;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정자", columnDefinition = "nchar(10)")
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer contractCode;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String employeeCode;
    }
}