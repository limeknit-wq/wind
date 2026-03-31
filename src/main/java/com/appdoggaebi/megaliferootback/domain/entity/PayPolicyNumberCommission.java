package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_증권번호별수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPolicyNumberCommission.Id.class)
public class PayPolicyNumberCommission {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드", insertable = false, updatable = false)
    private ContractMaster contractMaster;

    @jakarta.persistence.Id
    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 200)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 50)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "월초구분", length = 5)
    private String monthStartType;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @Column(name = "보험료")
    private Long insurancePremium;

    @Column(name = "환산보험료")
    private Long convertedInsurancePremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "초회수수료")
    private Long firstCommission;

    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "설계사수수료")
    private Long agentCommission;

    @Column(name = "관리자수수료")
    private Long managerCommission;

    @Column(name = "유치자수수료")
    private Long recruiterCommission;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "수령사원코드", length = 20)
    private String receivingEmployeeCode;

    @Column(name = "본부코드", length = 50)
    private String headquartersCode;

    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @Column(name = "팀코드", length = 50)
    private String teamCode;

    @Column(name = "비고", length = 250)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "분담금반영", length = 1)
    private String contributionReflection;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private String partnerCompany;
        private String policyNumber;
        private String contractCode;
        private String recruitEmployee;
        private String category;
        private Integer paymentInstallment;
        private String organizationName;
        private String status;
        private String contractDate;
        private String paymentMethod;
        private String productType;
        private String productName;
        private Long serialNumber;
    }
}
