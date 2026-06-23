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
@Table(name = "계약_장기신계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractJGSContractUpload.Id.class)
public class ContractJGSContractUpload {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "접수상태", length = 20)
    private String receiptStatus;

    @Column(name = "모집인사용인코드", length = 50)
    private String AgentCode;

    @Column(name = "모집인사원코드", length = 50)
    private String EmployeeCode;

    @Column(name = "모집인사원명", length = 50)
    private String EmployeeName;

    @Column(name = "원보험료")
    private Long originalPremium;

    @Column(name = "실납입보험료")
    private Long actualPaidPremium;

    @Column(name = "보험사환산P_1차년도")
    private Long insurerConvertedP1stYear;

    @Column(name = "보험사환산P_2차년도")
    private Long insurerConvertedP2ndYear;

    @Column(name = "보험사환산P_3차년도")
    private Long insurerConvertedP3rdYear;

    @Column(name = "MC_1차년도")
    private Long mc1stYear;

    @Column(name = "보험가입금액")
    private Long insuranceAmount;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "보종상세", length = 10)
    private String insuranceTypeDetail;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed;

    @Column(name = "납입기간종류", length = 1)
    private String paymentPeriodType;

    @Column(name = "보험기간", length = 20)
    private String insurancePeriod;

    @Column(name = "보험기간종류", length = 1)
    private String insurancePeriodType;

    @Column(name = "연금개시연령")
    private Integer pensionStartAge;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "계약자구분", length = 1)
    private String contractorType;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "계약자CEO명", length = 200)
    private String contractorCeoName;

    @Column(name = "계약자주민번호", length = 15)
    private String contractorResidentNumber;

    @Column(name = "계약자외국인구분", length = 1)
    private String contractorForeignerType;

    @Column(name = "계약자연락처", length = 20)
    private String contractor;

    @Column(name = "계약자연락처2", length = 20)
    private String contractor2;

    @Column(name = "계약자연락처3", length = 20)
    private String contractor3;

    @Column(name = "계약자휴대폰번호", length = 20)
    private String contractorMobile;

    @Column(name = "계약자휴대폰번호2", length = 20)
    private String contractorMobile2;

    @Column(name = "계약자휴대폰번호3", length = 20)
    private String contractorMobile3;

    @Column(name = "계약자이메일", length = 50)
    private String contractorEmail;

    @Column(name = "계약자우편번호", length = 6)
    private String contractorZipCode;

    @Column(name = "계약자주소", length = 100)
    private String contractor4;

    @Column(name = "계약자상세주소", length = 100)
    private String contractorDetail;

    @Column(name = "주피보험자구분", length = 1)
    private String insuredType;

    @Column(name = "주피보험자", length = 80)
    private String Insured;

    @Column(name = "주피보험자CEO명", length = 200)
    private String insuredCeoName;

    @Column(name = "주피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "주피보험자외국인구분", length = 1)
    private String insuredForeignerType;

    @Column(name = "주피보험자연락처", length = 20)
    private String Insured2;

    @Column(name = "주피보험자연락처2", length = 20)
    private String Insured22;

    @Column(name = "주피보험자연락처3", length = 20)
    private String Insured3;

    @Column(name = "주피보험자휴대폰번호", length = 20)
    private String insuredMobile;

    @Column(name = "주피보험자휴대폰번호2", length = 20)
    private String insuredMobile2;

    @Column(name = "주피보험자휴대폰번호3", length = 20)
    private String insuredMobile3;

    @Column(name = "주피보험자이메일", length = 50)
    private String insuredEmail;

    @Column(name = "주피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "주피보험자주소", length = 100)
    private String insuredAddress;

    @Column(name = "주피보험자상세주소", length = 100)
    private String insuredDetailAddress;

    @Column(name = "종피보험자1", length = 80)
    private String Insured1;

    @Column(name = "종피보험자2", length = 80)
    private String Insured23;

    @Column(name = "자동이체은행명", length = 50)
    private String Transfer2BankName;

    @Column(name = "자동이체계좌번호", length = 30)
    private String Transfer2AccountNumber;

    @Column(name = "자동이체예금주", length = 50)
    private String Transfer2AccountHolder;

    @Column(name = "이체일", length = 10)
    private String transfer2;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "계약상태_원수사", length = 50)
    private String contractStatusInsurer;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "본인계약정보")
    private Integer selfContractInfo;

    @Column(name = "갱신여부", length = 1)
    private String renewalYn;

    @Column(name = "모바일계약여부", length = 1)
    private String mobileContractYn;

    @Column(name = "월납P")
    private Long monthlyPremium;

    @Column(name = "월납환산P")
    private Long monthlyConvertedPremium;

    @Column(name = "환산P_1차년도")
    private Long convertedP1stYear;

    @Column(name = "환산P_2차년도")
    private Long convertedP2ndYear;

    @Column(name = "환산P_3차년도")
    private Long convertedP3rdYear;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "정산_보험료")
    private Long settlement_Premium;

    @Column(name = "정산_월납P")
    private Long settlement_MonthlyPremium;

    @Column(name = "정산_월납환산P")
    private Long settlement_MonthlyConvertedPremium;

    @Column(name = "정산_환산성적")
    private Long settlement_Conversion;

    @Column(name = "정산_보험가입금액")
    private Long settlement_InsuranceAmount;

    @Column(name = "만기기간", length = 20)
    private String colUnnamed2;

    @Column(name = "업로드구분", length = 20)
    private String uploadCategory;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "계약반영여부", length = 50)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 500)
    private String contract;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private String receiptStatus;
    }
}