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

@Entity
@Table(name = "계약_당월_실효연체")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractCurrentMonthSHOCh.Id.class)
public class ContractCurrentMonthSHOCh {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 6)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 1)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "최종납월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "최종납회")
    private Integer colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집지점코드", length = 10)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 10)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "계약자주민번호", length = 13)
    private String contractorResidentNumber;

    @jakarta.persistence.Id
    @Column(name = "보험종류명", length = 100)
    private String insuranceKindName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "이체희망일", length = 2)
    private String transfer2;

    @jakarta.persistence.Id
    @Column(name = "이체은행코드", length = 3)
    private String transfer2BankCode;

    @jakarta.persistence.Id
    @Column(name = "예금주명", length = 50)
    private String accountHolderName;

    @jakarta.persistence.Id
    @Column(name = "이체계좌번호", length = 20)
    private String transfer2AccountNumber;

    @jakarta.persistence.Id
    @Column(name = "미이체사유", length = 100)
    private String transfer2Alt;

    @jakarta.persistence.Id
    @Column(name = "자택전화지역번호", length = 4)
    private String TelephoneNumber;

    @jakarta.persistence.Id
    @Column(name = "자택전화국번호", length = 4)
    private String TelephoneNumber2;

    @jakarta.persistence.Id
    @Column(name = "자택전화개별번호", length = 4)
    private String TelephoneByNumber;

    @jakarta.persistence.Id
    @Column(name = "직장전화지역번호", length = 4)
    private String TelephoneNumber3;

    @jakarta.persistence.Id
    @Column(name = "직장전화국번호", length = 4)
    private String TelephoneNumber4;

    @jakarta.persistence.Id
    @Column(name = "직장전화개별번호", length = 4)
    private String TelephoneByNumber2;

    @jakarta.persistence.Id
    @Column(name = "휴대폰통신사번호", length = 4)
    private String mobileNumber;

    @jakarta.persistence.Id
    @Column(name = "휴대폰국번호", length = 4)
    private String mobileNumber2;

    @jakarta.persistence.Id
    @Column(name = "휴대폰개별번호", length = 4)
    private String mobileByNumber;

    @jakarta.persistence.Id
    @Column(name = "통화구분", length = 3)
    private String categoryAlt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private String category;
        private String policyNumber;
        private String contractDate;
        private String DateValue;
        private String colUnnamed;
        private Integer colUnnamed2;
        private String SubBranchCode;
        private String recruiterCode;
        private String contractorName;
        private String contractorResidentNumber;
        private String insuranceKindName;
        private Long totalPremium;
        private String transfer2;
        private String transfer2BankCode;
        private String accountHolderName;
        private String transfer2AccountNumber;
        private String transfer2Alt;
        private String TelephoneNumber;
        private String TelephoneNumber2;
        private String TelephoneByNumber;
        private String TelephoneNumber3;
        private String TelephoneNumber4;
        private String TelephoneByNumber2;
        private String mobileNumber;
        private String mobileNumber2;
        private String mobileByNumber;
        private String categoryAlt;
    }
}