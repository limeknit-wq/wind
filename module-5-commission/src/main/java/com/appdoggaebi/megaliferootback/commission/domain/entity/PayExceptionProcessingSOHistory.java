package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "Pay_예외처리_수입_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayExceptionProcessingSOHistory.Id.class)
public class PayExceptionProcessingSOHistory {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "예외처리구분", length = 20)
    private String exceptionType;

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

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "해당사원직접반영", columnDefinition = "char(1)")
    private String directReflection;

    @Column(name = "분담금반영여부", columnDefinition = "char(1)")
    private String contributionReflectionYn;

    @Column(name = "시책여부", columnDefinition = "char(1)")
    private String policyYn;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "작업내용", length = 300)
    private String Content;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private Long serialNumber;
        private String exceptionType;
    }
}