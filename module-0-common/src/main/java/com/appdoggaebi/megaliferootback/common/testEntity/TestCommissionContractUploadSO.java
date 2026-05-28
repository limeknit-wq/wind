package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 테스트용 수수료계약업로드_수입 엔티티.
 * 원본: commission.domain.entity.CommissionContractUploadSO
 * SP: P_수수료상세_사원_CJLIFE에서 UPDATE (L149, L158)
 */
@Entity
@Table(name = "TEST_수수료계약업로드_수입")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TestCommissionContractUploadSO {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "적용월", length = 6)
    private String applyMonth;

    @Column(name = "수금사원", length = 15)
    private String collectionEmployee;

    @Column(name = "수수료직급", length = 20)
    private String commissionPositionGrade;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "보험사", length = 50)
    private String insuranceCompany;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "상품종류", length = 30)
    private String productCategory;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "환산2차")
    private Long conversion2;

    @Column(name = "환산3차")
    private Long conversion3;

    @Column(name = "효율성적")
    private Long rate;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String paymentPeriod;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "상태변경일자", length = 8)
    private String statusChangeDate;

    @Column(name = "종납회차")
    private Integer lastInstallment;

    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "분급회차")
    private Integer splitInstallment;

    @Column(name = "수입수수료")
    private Integer incomeCommission;

    @Column(name = "환수율", precision = 18, scale = 3)
    private BigDecimal refundRate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
