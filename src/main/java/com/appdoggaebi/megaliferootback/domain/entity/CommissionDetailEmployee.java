package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료상세_사원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionDetailEmployee.Id.class)
public class CommissionDetailEmployee {

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 10)
    private String paymentDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부코드", insertable = false, updatable = false)
    private Headquarters headquarters;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 7)
    private String branchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사코드", insertable = false, updatable = false)
    private Branch branch;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 7)
    private String subBranchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점코드", insertable = false, updatable = false)
    private SubBranch subBranch;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 7)
    private String teamCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "팀코드", insertable = false, updatable = false)
    private Team team;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 30)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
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

    @jakarta.persistence.Id
    @Column(name = "수수료집계구분", length = 10)
    private String commissionAggregationType;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 20)
    private String collectionEmployeeCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납입보험료")
    private Long paidInsurancePremium;

    @Column(name = "환산보험료")
    private Long convertedInsurancePremium;

    @Column(name = "지급율", precision = 5, scale = 2)
    private BigDecimal paymentRate;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "기지급일", length = 10)
    private String previousPaymentDate;

    @Column(name = "마감구분", length = 20)
    private String closingType;

    @Column(name = "수수료구분명", length = 20)
    private String commissionTypeName;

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
        private String paymentDate;
        private String employeeCode;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String commissionName;
        private String partnerCompany;
        private String policyNumber;
        private Integer installment;
        private String commissionType;
        private String paymentType;
        private String commissionAggregationType;
        private String collectionEmployeeCode;
    }
}
