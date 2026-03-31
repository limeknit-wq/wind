package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_수수료_예외처리2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionException2.Id.class)
public class PayCommissionException2 {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "예외처리구분", length = 10)
    private String exceptionType;

    @Column(name = "등록사원코드", length = 20)
    private String registerEmployeeCode;

    @Column(name = "엑셀등록여부", columnDefinition = "char(1)")
    private String excelRegistrationYn;

    @Column(name = "지사장코드", length = 20)
    private String branchManagerCode;

    @Column(name = "수금사원", length = 20)
    private String collectionEmployee;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "공제액")
    private Long deductionAmount;

    @Column(name = "과표여부", columnDefinition = "char(1)")
    private String taxBaseYn;

    @Column(name = "기지급공제여부", columnDefinition = "char(1)")
    private String previousPaymentDeductionYn;

    @Column(name = "원천세공제여부", columnDefinition = "char(1)")
    private String withholdingTaxDeductionYn;

    @Column(name = "지급_공제항목", length = 100)
    private String paymentDeductionItem;

    @Column(name = "해당사원직접반영", columnDefinition = "char(1)")
    private String directReflectionYn;

    @Column(name = "분담금반영여부", columnDefinition = "char(1)")
    private String contributionReflectionYn;

    @Column(name = "시책여부", columnDefinition = "char(1)")
    private String policyYn;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "보험사코드", length = 20, insertable = false, updatable = false)
    private String insuranceCompanyCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드")
    private InsuranceCompanyCode insuranceCompany;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "본부코드", length = 20)
    private String headquartersCode;

    @Column(name = "지사코드", length = 20)
    private String branchCode;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "팀코드", length = 20)
    private String teamCode;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록일자")
    private LocalDateTime registrationDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private Long serialNumber;
    }
}
