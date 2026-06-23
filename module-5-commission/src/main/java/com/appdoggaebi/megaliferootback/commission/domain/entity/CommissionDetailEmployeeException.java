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
@Table(name = "수수료상세_사원예외")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionDetailEmployeeException.Id.class)
public class CommissionDetailEmployeeException {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "센터코드", length = 15)
    private String centerCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 30)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 15)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 20)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "지급율", precision = 5, scale = 2)
    private BigDecimal paymentRate;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "기지급일", length = 10)
    private String previousPaymentDate;

    @Column(name = "마감구분", length = 20)
    private String closingType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String centerCode;
        private String teamCode;
        private String commissionName;
        private String policyNumber;
        private Integer installment;
        private String commissionType;
        private String paymentType;
    }
}