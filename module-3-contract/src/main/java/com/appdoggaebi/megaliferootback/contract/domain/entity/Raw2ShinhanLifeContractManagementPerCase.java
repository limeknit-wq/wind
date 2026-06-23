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
@Table(name = "RAW2_신한생명_계약관리건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeContractManagementPerCase.Id.class)
public class Raw2ShinhanLifeContractManagementPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "해당인사번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "월초보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "항목명", length = 50)
    private String itemName;

    @jakarta.persistence.Id
    @Column(name = "최초환산보험료1차년도")
    private Long convertedPremium1YearAlt;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "결과수치데이터")
    private Long result;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "연체부활값")
    private Long overdue;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드명", length = 50)
    private String contractDetailStatusCodeName;

    @jakarta.persistence.Id
    @Column(name = "저축상품구분", length = 50)
    private String ProductType;

    @jakarta.persistence.Id
    @Column(name = "종신상품구분", length = 50)
    private String ProductType2;

    @jakarta.persistence.Id
    @Column(name = "연금상품구분", length = 50)
    private String ProductType3;

    @jakarta.persistence.Id
    @Column(name = "판매채널구분코드", length = 50)
    private String salesChannelCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "소속조직명", length = 100)
    private String OrganizationName;

    @jakarta.persistence.Id
    @Column(name = "모집자소속조직명", length = 100)
    private String recruiterOrganizationName;

    @jakarta.persistence.Id
    @Column(name = "환산보험료2차년도")
    private Long convertedPremium2Year;

    @jakarta.persistence.Id
    @Column(name = "환산보험료3차년도")
    private Long convertedPremium3Year;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "생산성보너스")
    private Long colUnnamed;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceContractNumber;
        private String recruiterNumber;
        private String Number;
        private String contractorName;
        private Long Premium;
        private String itemName;
        private Long convertedPremium1YearAlt;
        private String closing;
        private String productName;
        private Long result;
        private Long installment;
        private Long overdue;
        private Long convertedPremium1Year;
        private Long paymentInstallment;
        private String contractDate;
        private String contractDetailStatusCodeName;
        private String ProductType;
        private String ProductType2;
        private String ProductType3;
        private String salesChannelCategoryCode;
        private String OrganizationName;
        private String recruiterOrganizationName;
        private Long convertedPremium2Year;
        private Long convertedPremium3Year;
        private String insuranceType;
        private Long colUnnamed;
    }
}