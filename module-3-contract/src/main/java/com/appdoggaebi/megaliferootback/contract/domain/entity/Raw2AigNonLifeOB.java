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
@Table(name = "RAW2_AIG손보_일반")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2AigNonLifeOB.Id.class)
public class Raw2AigNonLifeOB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "지급순번", length = 10)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "취급자명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "대표대리점", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "이익센터코드", length = 50)
    private String CenterCode;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "구계약번호", length = 50)
    private String contractNumberAlt;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "보험종기", length = 10)
    private String insurance2;

    @jakarta.persistence.Id
    @Column(name = "총보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수입보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "기업보험기본수수료")
    private Long InsuranceCommission;

    @jakarta.persistence.Id
    @Column(name = "개인보험기본수수료")
    private Long InsuranceCommission2;

    @jakarta.persistence.Id
    @Column(name = "패키지보험선지급수수료")
    private Long InsuranceAdvancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "일반비례계")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "생산물배상책임보험성과수수료")
    private Long InsurancePerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "신규고객계약성과수수료")
    private Long CustomerContractPerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 10)
    private String paymentDate2;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 50)
    private String agentName;

    @jakarta.persistence.Id
    @Column(name = "특종보험성과")
    private Long InsurancePerformance;

    @jakarta.persistence.Id
    @Column(name = "금융보험부성과")
    private Long InsurancePerformance2;

    @jakarta.persistence.Id
    @Column(name = "금융보험부신규성과")
    private Long InsurancePerformance3;

    @jakarta.persistence.Id
    @Column(name = "개인정보보호성과")
    private Long privacyInfoPerformance;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String payment;
        private String colUnnamed;
        private String Name;
        private String colUnnamed2;
        private String CenterCode;
        private String productCode;
        private String productName;
        private String contractNumber;
        private String contractNumberAlt;
        private String contractorName;
        private Long installment;
        private String colUnnamed3;
        private String contractStatus;
        private String insurance;
        private String insurance2;
        private Long Premium;
        private Long Premium2;
        private Long InsuranceCommission;
        private Long InsuranceCommission2;
        private Long InsuranceAdvancePaymentCommission;
        private Long colUnnamed4;
        private Long InsurancePerformanceCommission;
        private Long CustomerContractPerformanceCommission;
        private String contractDate;
        private String DateValue;
        private String paymentDate2;
        private String agent;
        private String agentName;
        private Long InsurancePerformance;
        private Long InsurancePerformance2;
        private Long InsurancePerformance3;
        private Long privacyInfoPerformance;
    }
}