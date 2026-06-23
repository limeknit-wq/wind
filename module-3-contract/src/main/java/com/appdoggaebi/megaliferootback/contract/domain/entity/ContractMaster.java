package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "계약마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMaster.Id.class)
public class ContractMaster {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "단체증권번호", length = 100)
    private String groupPolicyNumber;

    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "수정계약일자", length = 8)
    private String modifiedContractDate;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종기일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "계약구분", length = 10)
    private String contractType;

    @Column(name = "보종코드", length = 20)
    private String insuranceTypeCode;

    @Column(name = "보종상세", length = 20)
    private String insuranceTypeDetail;

    @Column(name = "상품군", length = 10)
    private String productGroup;

    @Column(name = "보험사상품코드", length = 30)
    private String insuranceProductCode;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 300)
    private String productName;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "수금방법", length = 20)
    private String collectionMethod;

    @Column(name = "납기코드", length = 20)
    private String paymentDueCode;

    @Column(name = "납입기간종류", length = 1)
    private String paymentPeriodType;

    @Column(name = "납기명", length = 20)
    private String paymentDueName;

    @Column(name = "보험기간", length = 20)
    private String insurancePeriod;

    @Column(name = "보험기간종류", length = 1)
    private String insurancePeriodType;

    @Column(name = "연금개시연령")
    private Integer pensionStartAge;

    @Column(name = "만기일자", length = 8)
    private String maturityDate;

    @Column(name = "만기일자2", length = 8)
    private String maturityDate2;

    @Column(name = "소멸일자", length = 8)
    private String expiryDate;

    @Column(name = "도래회차")
    private Integer upcomingInstallment;

    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @Column(name = "최종납입일", length = 8)
    private String lastPaymentDate;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "수금상태", length = 30)
    private String Status;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "계약상태_원수사", length = 50)
    private String contractStatusInsurer;

    @Column(name = "계약상태_지사", length = 50)
    private String contractStatusBranch;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "반송사유", length = 50)
    private String returnReason;

    @Column(name = "보험가입금액")
    private Long insuranceAmount;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "원보험료")
    private Long originalPremium;

    @Column(name = "실보험료")
    private Long actualPremium;

    @Column(name = "월납P")
    private Long monthlyPremium;

    @Column(name = "월납환산P")
    private Long monthlyConvertedPremium;

    @Column(name = "보험사환산P_1차년도")
    private Long insurerConvertedP1stYear;

    @Column(name = "보험사환산P_2차년도")
    private Long insurerConvertedP2ndYear;

    @Column(name = "보험사환산P_3차년도")
    private Long insurerConvertedP3rdYear;

    @Column(name = "환산P_1차년도")
    private Long convertedP1stYear;

    @Column(name = "환산P_2차년도")
    private Long convertedP2ndYear;

    @Column(name = "환산P_3차년도")
    private Long convertedP3rdYear;

    @Column(name = "MC_1차년도")
    private Long mc1stYear;

    @Column(name = "MC_2차년도")
    private Long mc2ndYear;

    @Column(name = "MC_3차년도")
    private Long mc3rdYear;

    @Column(name = "총환산P")
    private Long totalConvertedPremium;

    @Column(name = "모집사용인코드", length = 20)
    private String recruitAgentCode;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "관리인사용인코드", length = 20)
    private String managerAgentCode;

    @Column(name = "관리사원코드", length = 10)
    private String managerEmployeeCode;

    @Column(name = "수금사용인코드", length = 20)
    private String collectionAgentCode;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "계약자고객번호")
    private Long contractorCustomerNumber;

    @Column(name = "계약자구분", length = 1)
    private String contractorType;

    @Column(name = "계약자명", length = 200)
    private String contractorName;

    @Column(name = "계약자CEO명", length = 200)
    private String contractorCeoName;

    @Column(name = "계약자주민번호", length = 15)
    private String contractorResidentNumber;

    @Column(name = "계약자외국인구분", length = 1)
    private String contractorForeignerType;

    @Column(name = "계약자전화번호", length = 50)
    private String contractorPhone;

    @Column(name = "계약자전화번호2", length = 20)
    private String contractorPhone2;

    @Column(name = "계약자전화번호3", length = 20)
    private String contractorPhone3;

    @Column(name = "계약자휴대폰번호", length = 50)
    private String contractorMobile;

    @Column(name = "계약자휴대폰번호2", length = 20)
    private String contractorMobile2;

    @Column(name = "계약자휴대폰번호3", length = 20)
    private String contractorMobile3;

    @Column(name = "계약자이메일", length = 80)
    private String contractorEmail;

    @Column(name = "계약자우편번호", length = 6)
    private String contractorZipCode;

    @Column(name = "계약자주소1", length = 150)
    private String contractorAddress1;

    @Column(name = "계약자주소2", length = 100)
    private String contractorAddress2;

    @Column(name = "계약자직업", length = 50)
    private String contractorJob;

    @Column(name = "주피보험자고객번호")
    private Long insuredCustomerNumber;

    @Column(name = "주피보험자구분", length = 1)
    private String insuredType;

    @Column(name = "주피보험자명", length = 200)
    private String insuredName;

    @Column(name = "주피보험자CEO명", length = 200)
    private String insuredCeoName;

    @Column(name = "주피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "주피보험자외국인구분", length = 1)
    private String insuredForeignerType;

    @Column(name = "주피보험자전화번호", length = 50)
    private String insuredPhone;

    @Column(name = "주피보험자전화번호2", length = 20)
    private String insuredPhone2;

    @Column(name = "주피보험자전화번호3", length = 20)
    private String insuredPhone3;

    @Column(name = "주피보험자휴대폰번호", length = 50)
    private String insuredMobile;

    @Column(name = "주피보험자휴대폰번호2", length = 20)
    private String insuredMobile2;

    @Column(name = "주피보험자휴대폰번호3", length = 20)
    private String insuredMobile3;

    @Column(name = "주피보험자이메일", length = 80)
    private String insuredEmail;

    @Column(name = "주피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "주피보험자주소", length = 150)
    private String insuredAddress;

    @Column(name = "주피보험자상세주소", length = 100)
    private String insuredDetailAddress;

    @Column(name = "주피보험자직업", length = 50)
    private String insuredJob;

    @Column(name = "계약자와관계", length = 20)
    private String contractorRelation;

    @Column(name = "이체희망일자", length = 10)
    private String desiredTransferDate;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "은행명", length = 30)
    private String bankName;

    @Column(name = "계좌번호", length = 30)
    private String accountNumber;

    @Column(name = "예금주", length = 30)
    private String accountHolder;

    @Column(name = "예금주주민번호", length = 15)
    private String accountHolderResidentNumber;

    @Column(name = "가상계좌", length = 50)
    private String virtualAccount;

    @Column(name = "계약이관구분", length = 10)
    private String contractTransferType;

    @Column(name = "배서구분", length = 20)
    private String endorsementType;

    @Column(name = "접수상태", length = 10)
    private String receiptStatus;

    @Column(name = "조정율", columnDefinition = "float")
    private Double adjustmentRate;

    @Column(name = "상품별환산율", columnDefinition = "float")
    private Double productConversionRate;

    @Column(name = "익월수수료적용여부", length = 1)
    private String nextMonthCommissionApplyYn;

    @Column(name = "선납여부", length = 1)
    private String prepaymentYn;

    @Column(name = "선납개월수")
    private Integer prepaymentMonths;

    @Column(name = "계약컨셉", length = 50)
    private String contractConcept;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Column(name = "본인계약정보")
    private Integer selfContractInfo;

    @Column(name = "고액계약여부")
    private Integer highValueContractYn;

    @Column(name = "갱신여부", length = 1)
    private String renewalYn;

    @Column(name = "모바일계약여부", length = 1)
    private String mobileContractYn;

    @Column(name = "개인정보동의ID")
    private Long privacyConsentId;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "계약아이디")
    private Integer contractId;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "원수사수금사용인코드", length = 50)
    private String insurerCollectionAgentCode;

    @Column(name = "원수사수금사원코드", length = 10)
    private String insurerCollectionEmployeeCode;

    @Column(name = "상태변경일자", length = 10)
    private String statusChangeDate;

    @Column(name = "전출일", length = 8)
    private String transferOutDate;

    @Column(name = "전입일", length = 8)
    private String transferInDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}