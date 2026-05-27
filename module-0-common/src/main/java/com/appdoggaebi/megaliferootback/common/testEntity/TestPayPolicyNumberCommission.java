package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 Pay_증권번호별수수료 엔티티.
 * 원본: commission.domain.entity.PayPolicyNumberCommission
 * SP: P_Pay_증권번호별수수료집계 (DELETE+INSERT L1301-L1422)
 */
@Entity
@Table(name = "TEST_Pay_증권번호별수수료")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(TestPayPolicyNumberCommission.PK.class)
public class TestPayPolicyNumberCommission {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Id
    @Column(name = "제휴사", length = 20)
    private String partnerCompany;

    @Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @Id
    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @Id
    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @Id
    @Column(name = "구분", length = 50)
    private String category;

    @Id
    @Column(name = "상세구분", length = 50)
    private String detailType;

    @Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "조직명", length = 200)
    private String organizationName;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품구분", length = 50)
    private String productType;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "월초구분", length = 5)
    private String monthStartType;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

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
    private Long plannerCommission;

    @Column(name = "관리자수수료")
    private Long managerCommission;

    @Column(name = "유치자수수료")
    private Long recruiterCommission;

    @Column(name = "분담금반영", length = 1)
    private String contributionReflection;

    @Column(name = "자동차비례수수료")
    private Long autoProportionalCommission;

    @Column(name = "자동차성과수수료")
    private Long autoPerformanceCommission;

    @Column(name = "수금수수료")
    private Long collectionCommission;

    @Column(name = "OA환산")
    private Long oaConversion;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "수령사원코드", length = 20)
    private String receiverEmployeeCode;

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

    @Column(name = "비고", length = 250)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금본부코드", length = 10)
    private String collectionHeadquartersCode;

    @Column(name = "수금지사코드", length = 10)
    private String collectionBranchCode;

    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @Column(name = "수금센터코드", length = 10)
    private String collectionCenterCode;

    @Column(name = "수금팀코드", length = 10)
    private String collectionTeamCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PK implements Serializable {
        private String performanceMonth;
        private String partnerCompany;
        private String policyNumber;
        private String contractCode;
        private String recruitEmployee;
        private String collectionEmployee;
        private String category;
        private String detailType;
        private Integer paymentInstallment;
    }
}
