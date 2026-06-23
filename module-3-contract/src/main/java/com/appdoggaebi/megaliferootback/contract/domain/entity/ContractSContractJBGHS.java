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
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_신계약중복건합산")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractSContractJBGHS {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "FP코드", length = 10)
    private String fPCode;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "월납환산P")
    private Long monthlyConvertedPremium;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "보험가입금액")
    private Long insuranceAmount;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "주피보험자명", length = 50)
    private String insuredName;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "계약자주민번호", length = 15)
    private String contractorResidentNumber;

    @Column(name = "계약자연락처", length = 20)
    private String contractor;

    @Column(name = "계약자주소", length = 100)
    private String contractor2;

    @Column(name = "주피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "주피보험자연락처", length = 20)
    private String Insured;

    @Column(name = "주피보험자주소", length = 100)
    private String insuredAddress;

    @Column(name = "자동이체은행명", length = 30)
    private String Transfer2BankName;

    @Column(name = "자동이체계좌번호", length = 30)
    private String Transfer2AccountNumber;

    @Column(name = "자동이체예금주명", length = 30)
    private String Transfer2AccountHolderName;

    @Column(name = "이체일", length = 10)
    private String transfer2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}