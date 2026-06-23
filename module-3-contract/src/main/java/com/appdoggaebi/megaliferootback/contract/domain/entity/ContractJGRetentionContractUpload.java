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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_장기보유계약업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractJGRetentionContractUpload.Id.class)
public class ContractJGRetentionContractUpload {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "모집인사용인코드", length = 50)
    private String AgentCode;

    @Column(name = "모집인사원코드", length = 50)
    private String EmployeeCode;

    @Column(name = "모집인사원명", length = 50)
    private String EmployeeName;

    @Column(name = "수금인사용인코드", length = 50)
    private String AgentCode2;

    @Column(name = "수금인사원코드", length = 50)
    private String EmployeeCode2;

    @Column(name = "수금인사원명", length = 50)
    private String EmployeeName2;

    @Column(name = "보험가입금액")
    private Long insuranceAmount;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "실보험료")
    private Long actualPremium;

    @Column(name = "월납환산P")
    private Long monthlyConvertedPremium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "자체성적")
    private Long colUnnamed;

    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @Column(name = "최종납입월도", length = 8)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPayDate;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "계약상태_원수사", length = 50)
    private String contractStatusInsurer;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "주피보험자", length = 80)
    private String Insured;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "상품군", length = 10)
    private String productGroup;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "납기코드")
    private Integer paymentDueCode;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed2;

    @Column(name = "납기명", length = 20)
    private String paymentDueName;

    @Column(name = "만기기간", length = 20)
    private String colUnnamed3;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "수금방법", length = 50)
    private String collectionMethod;

    @Column(name = "이체일", length = 10)
    private String transfer2;

    @Column(name = "수정률", precision = 18, scale = 4)
    private BigDecimal colUnnamed4;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "납입회차")
    private Long paymentInstallment;

    @Column(name = "계약자주민번호", length = 15)
    private String contractorResidentNumber;

    @Column(name = "계약자연락처", length = 20)
    private String contractor;

    @Column(name = "계약자이메일", length = 50)
    private String contractorEmail;

    @Column(name = "계약자우편번호", length = 6)
    private String contractorZipCode;

    @Column(name = "계약자주소", length = 100)
    private String contractor2;

    @Column(name = "계약자상세주소", length = 100)
    private String contractorDetail;

    @Column(name = "계약자직업", length = 50)
    private String contractorJob;

    @Column(name = "주피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "주피보험자연락처", length = 20)
    private String Insured2;

    @Column(name = "주피보험자이메일", length = 50)
    private String insuredEmail;

    @Column(name = "주피보험자우편번호", length = 6)
    private String insuredZipCode;

    @Column(name = "주피보험자주소", length = 100)
    private String insuredAddress;

    @Column(name = "주피보험자상세주소", length = 100)
    private String insuredDetailAddress;

    @Column(name = "주피보험자직업", length = 50)
    private String insuredJob;

    @Column(name = "자동이체은행명", length = 30)
    private String Transfer2BankName;

    @Column(name = "자동이체계좌번호", length = 30)
    private String Transfer2AccountNumber;

    @Column(name = "자동이체예금주", length = 30)
    private String Transfer2AccountHolder;

    @Column(name = "계약이관구분", length = 10)
    private String contractTransferType;

    @Column(name = "계약반영여부", length = 2)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 500)
    private String contract;

    @Column(name = "수금반영여부", length = 1)
    private String Yn;

    @Column(name = "등록사원코드", length = 50)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 50)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "보험사상품코드", length = 30)
    private String insuranceProductCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long serialNumber;
    }
}