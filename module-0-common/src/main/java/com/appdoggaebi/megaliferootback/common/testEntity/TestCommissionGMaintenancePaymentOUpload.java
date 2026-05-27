package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 수수료기유지지급액업로드 엔티티.
 * 원본: commission.domain.entity.CommissionGMaintenancePaymentOUpload
 * SP: P_수수료상세_기유지지급액업로드_MCB (UPDATE L22,L28)
 */
@Entity
@Table(name = "수수료기유지지급액업로드_TEST")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(TestCommissionGMaintenancePaymentOUpload.PK.class)
public class TestCommissionGMaintenancePaymentOUpload {

    @Id
    @Column(name = "마감월", length = 6)
    private String closingMonth;

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "보험료")
    private Integer premium;

    @Column(name = "환산보험료")
    private Integer convertedPremium;

    @Column(name = "지급회차")
    private Integer paymentInstallment;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "사업단장코드", length = 15)
    private String businessUnitHeadCode;

    @Column(name = "지사장코드", length = 15)
    private String branchManagerCode;

    @Column(name = "지점장코드", length = 15)
    private String subBranchHeadCode;

    @Column(name = "팀장코드", length = 15)
    private String teamLeaderCode;

    @Column(name = "사업단장수수료")
    private Long businessUnitHeadCommission;

    @Column(name = "지사장수수료")
    private Long branchManagerCommission;

    @Column(name = "지점장수수료")
    private Long subBranchHeadCommission;

    @Column(name = "팀장수수료")
    private Long teamLeaderCommission;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "상품종류", length = 100)
    private String productCategory;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PK implements Serializable {
        private String closingMonth;
        private Integer seq;
    }
}
