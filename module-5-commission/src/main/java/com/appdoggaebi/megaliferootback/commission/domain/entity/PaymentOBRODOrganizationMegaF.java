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
@Table(name = "지급_오버라이드조직_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentOBRODOrganizationMegaF {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "센터코드", length = 10)
    private String centerCode;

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

    @Column(name = "보험사구분", length = 10)
    private String insuranceCompanyType;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "장기관리자코드1", length = 15)
    private String ManagerCode1;

    @Column(name = "장기관리자코드2", length = 15)
    private String ManagerCode2;

    @Column(name = "장기관리자코드3", length = 15)
    private String ManagerCode3;

    @Column(name = "장기관리자코드4", length = 15)
    private String ManagerCode4;

    @Column(name = "장기관리자코드5", length = 15)
    private String ManagerCode5;

    @Column(name = "일반관리자코드1", length = 15)
    private String ManagerCode12;

    @Column(name = "자동차관리자코드1", length = 15)
    private String autoManagerCode1;

    @Column(name = "자동차수입관리자코드1", length = 15)
    private String autoManagerCode12;

    @Column(name = "자동차추가관리자코드1", length = 15)
    private String autoManagerCode13;

    @Column(name = "자동차추가관리자코드2", length = 15)
    private String autoManagerCode2;

    @Column(name = "유치자코드1", length = 15)
    private String Code1;

    @Column(name = "장기관리자율1", precision = 10, scale = 3)
    private BigDecimal ManagerRate1;

    @Column(name = "장기관리자율2", precision = 10, scale = 3)
    private BigDecimal ManagerRate2;

    @Column(name = "장기관리자율3", precision = 10, scale = 3)
    private BigDecimal ManagerRate3;

    @Column(name = "장기관리자율4", precision = 10, scale = 3)
    private BigDecimal ManagerRate4;

    @Column(name = "장기관리자율5", precision = 10, scale = 3)
    private BigDecimal ManagerRate5;

    @Column(name = "일반관리자율1", precision = 10, scale = 3)
    private BigDecimal ManagerRate12;

    @Column(name = "자동차관리자율1", precision = 10, scale = 3)
    private BigDecimal autoManagerRate1;

    @Column(name = "자동차수입관리자율1", precision = 10, scale = 3)
    private BigDecimal autoManagerRate12;

    @Column(name = "자동차추가관리자율1", precision = 10, scale = 3)
    private BigDecimal autoManagerRate13;

    @Column(name = "자동차추가관리자율2", precision = 10, scale = 3)
    private BigDecimal autoManagerRate2;

    @Column(name = "유치자율1", precision = 10, scale = 3)
    private BigDecimal Rate1;

    @Column(name = "규정번호", length = 100)
    private String ruleNumber;

    @Column(name = "비고", length = 200)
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