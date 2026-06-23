package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 계약마스터_GA_2V 뷰 Entity
 *
 * SP P_통계_영업일보_총괄에서 사업단 모드 시 사용하는 뷰.
 * 원본 계약마스터_GA + 사원마스터V JOIN + SY_HRCODE JOIN으로 구성.
 * 원본에 없는 컬럼: 월납화보험료, 보험사구분, 보험사코드, 수금_직상점포,
 *                  사업단코드/본부코드/지점코드/센터코드/팀코드, 재직구분 등
 */
@Entity
@Table(name = "계약마스터_GA_2V")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMasterGa2V {

    @Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @Column(name = "모집사원코드", length = 15)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명")
    private String recruitEmployeeName;

    @Column(name = "모집_점포코드")
    private String recruitStoreCode;

    @Column(name = "모집_직상점포")
    private String recruitDirectStore;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명")
    private String collectionEmployeeName;

    @Column(name = "수금_점포코드")
    private String collectionStoreCode;

    @Column(name = "수금_직상점포")
    private String collectionDirectStore;

    @Column(name = "계약구분", length = 20)
    private String contractType;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @Column(name = "상품종류", length = 20)
    private String productGroup;

    @Column(name = "상품코드", length = 30)
    private String productCode;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "계약상태명")
    private String contractStatusName;

    @Column(name = "계약자", length = 50)
    private String contractorName;

    @Column(name = "피보험자", length = 50)
    private String insuredName;

    @Column(name = "납입보험료")
    private Integer paidPremium;

    @Column(name = "환산보험료")
    private Integer convertedPremium;

    @Column(name = "월납화보험료")
    private Long monthlyConvertedPremium;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPaymentDate;

    // ── 보험사 정보 (뷰에서 SY_HRCODE JOIN) ──

    @Column(name = "보험사코드")
    private String insuranceCompanyCode;

    @Column(name = "보험사명")
    private String insuranceCompanyName;

    @Column(name = "보험사구분", length = 4)
    private String insurerType;

    // ── 조직 정보 (뷰에서 사원마스터V JOIN) ──

    @Column(name = "사업단코드")
    private String businessUnitCode;

    @Column(name = "사업단명")
    private String businessUnitName;

    @Column(name = "본부코드")
    private String headquartersCode;

    @Column(name = "본부명")
    private String headquartersName;

    @Column(name = "지점코드")
    private String branchCode;

    @Column(name = "지점명")
    private String branchName;

    @Column(name = "센터코드")
    private String centerCode;

    @Column(name = "센터명")
    private String centerName;

    @Column(name = "팀코드")
    private String teamCode;

    @Column(name = "팀명")
    private String teamName;

    @Column(name = "재직구분")
    private String employmentStatus;

    // ── 기타 ──

    @Column(name = "보종상세", length = 10)
    private String productSubCategory;

    @Column(name = "보종코드", length = 10)
    private String productSubCode;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @Column(name = "구분", length = 30)
    private String category;
}
