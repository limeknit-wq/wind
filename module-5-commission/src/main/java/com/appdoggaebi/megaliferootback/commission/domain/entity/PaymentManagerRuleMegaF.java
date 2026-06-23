package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_관리자규정_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentManagerRuleMegaF {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사구분", length = 15)
    private String insuranceCompanyType;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "상품구분", length = 20)
    private String productType;

    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "직급코드", length = 5)
    private String positionGradeCode;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "본인계약포함여부", length = 1)
    private String ContractYn;

    @Column(name = "인원시작")
    private Integer colUnnamed;

    @Column(name = "인원종료")
    private Integer colUnnamed2;

    @Column(name = "입사시작")
    private Integer colUnnamed3;

    @Column(name = "입사종료")
    private Integer colUnnamed4;

    @Column(name = "시작구간")
    private Integer startRange;

    @Column(name = "종료구간")
    private Integer endRange;

    @Column(name = "수수료율", precision = 8, scale = 3)
    private BigDecimal commissionRate;

    @Column(name = "추가수수료율", precision = 8, scale = 3)
    private BigDecimal commissionRateAlt;

    @Column(name = "종료구분", length = 1)
    private String endType;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}