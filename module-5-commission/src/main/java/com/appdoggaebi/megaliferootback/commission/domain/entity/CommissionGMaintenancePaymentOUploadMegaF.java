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
@Table(name = "수수료기유지지급액업로드_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionGMaintenancePaymentOUploadMegaF.Id.class)
public class CommissionGMaintenancePaymentOUploadMegaF {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 6)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "상품종류", length = 100)
    private String productCategory;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "지급회차")
    private Integer paymentInstallment;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "사업단장코드", length = 10)
    private String businessUnitCodeCode;

    @Column(name = "지사장코드", length = 10)
    private String branchManagerCode;

    @Column(name = "지점장코드", length = 10)
    private String subBranchCodeCode;

    @Column(name = "센터장코드", length = 10)
    private String Code;

    @Column(name = "팀장코드", length = 10)
    private String teamCode;

    @Column(name = "유치자코드", length = 10)
    private String Code2;

    @Column(name = "사업단장수수료")
    private Long businessUnitCodeCommission;

    @Column(name = "지사장수수료")
    private Long branchManagerCommission;

    @Column(name = "지점장수수료")
    private Long subBranchCodeCommission;

    @Column(name = "센터장수수료")
    private Long Commission;

    @Column(name = "팀장수수료")
    private Long teamCommission;

    @Column(name = "유치자수수료")
    private Long recruiterCommission;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private Integer seq;
    }
}