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
@Table(name = "지급_오버라이드조직_공통")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentOBRODOrganizationGT {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "지급제한일자", length = 8)
    private String paymentDateValue;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "관리자코드1", length = 15)
    private String managerCode1;

    @Column(name = "관리자코드2", length = 15)
    private String managerCode2;

    @Column(name = "관리자코드3", length = 15)
    private String managerCode3;

    @Column(name = "관리자코드4", length = 15)
    private String managerCode4;

    @Column(name = "관리자코드5", length = 15)
    private String managerCode5;

    @Column(name = "관리자코드6", length = 15)
    private String managerCode6;

    @Column(name = "관리자코드7", length = 15)
    private String managerCode7;

    @Column(name = "유치자사원코드", length = 15)
    private String recruitEmployeeCode;

    @Column(name = "지급율1_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate1_1;

    @Column(name = "지급율1_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate1_2;

    @Column(name = "지급율1_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate1_3;

    @Column(name = "지급율2_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate2_1;

    @Column(name = "지급율2_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate2_2;

    @Column(name = "지급율2_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate2_3;

    @Column(name = "지급율3_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate3_1;

    @Column(name = "지급율3_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate3_2;

    @Column(name = "지급율3_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate3_3;

    @Column(name = "지급율4_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate4_1;

    @Column(name = "지급율4_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate4_2;

    @Column(name = "지급율4_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate4_3;

    @Column(name = "지급율5_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate5_1;

    @Column(name = "지급율5_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate5_2;

    @Column(name = "지급율5_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate5_3;

    @Column(name = "지급율6_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate6_1;

    @Column(name = "지급율6_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate6_2;

    @Column(name = "지급율6_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate6_3;

    @Column(name = "지급율7_1차년", precision = 10, scale = 3)
    private BigDecimal paymentRate7_1;

    @Column(name = "지급율7_2차년", precision = 10, scale = 3)
    private BigDecimal paymentRate7_2;

    @Column(name = "지급율7_3차년", precision = 10, scale = 3)
    private BigDecimal paymentRate7_3;

    @Column(name = "유치자지급율_1차년", precision = 10, scale = 3)
    private BigDecimal PaymentRate_1;

    @Column(name = "유치자지급율_2차년", precision = 10, scale = 3)
    private BigDecimal PaymentRate_2;

    @Column(name = "유치자지급율_3차년", precision = 10, scale = 3)
    private BigDecimal PaymentRate_3;

    @Column(name = "규정번호", length = 100)
    private String ruleNumber;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "입력구분", length = 20)
    private String Category;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}