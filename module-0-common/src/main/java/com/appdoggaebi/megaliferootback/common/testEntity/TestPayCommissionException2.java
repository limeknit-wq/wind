package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 Pay_수수료_예외처리2 엔티티.
 * 원본: commission.domain.entity.PayCommissionException2
 */
@Entity
@Table(name = "TEST_Pay_수수료_예외처리2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TestPayCommissionException2.Id.class)
public class TestPayCommissionException2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "예외처리구분", length = 20)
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

    @Column(name = "센터코드", length = 10)
    private String centerCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private Long serialNumber;
    }
}
