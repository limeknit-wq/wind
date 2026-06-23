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

@Entity
@Table(name = "RAW2_MG손보_자동차성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MgNonLifeAutoPerformance.Id.class)
public class Raw2MgNonLifeAutoPerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 50)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 50)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 50)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "코드", length = 50)
    private String code;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "위촉일", length = 50)
    private String commission2;

    @jakarta.persistence.Id
    @Column(name = "성향", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "정상영업활동", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "총수입보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "자가용수입보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "자가용우량지역실적")
    private Long Performance2;

    @jakarta.persistence.Id
    @Column(name = "자가용구성비", precision = 18, scale = 3)
    private BigDecimal colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "자가용우량대상", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "자가용지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "자가용KGA")
    private Long KGA;

    @jakarta.persistence.Id
    @Column(name = "자가용지급액")
    private Long PaymentAmount;

    @jakarta.persistence.Id
    @Column(name = "자가용목표손해율", precision = 18, scale = 3)
    private BigDecimal TargetRate;

    @jakarta.persistence.Id
    @Column(name = "자가용평가손해율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "우량수입보험료")
    private Long Premium3;

    @jakarta.persistence.Id
    @Column(name = "우량지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate2;

    @jakarta.persistence.Id
    @Column(name = "우량지급액")
    private Long PaymentAmount2;

    @jakarta.persistence.Id
    @Column(name = "마을버스수입보험료")
    private Long Premium4;

    @jakarta.persistence.Id
    @Column(name = "마을버스지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate3;

    @jakarta.persistence.Id
    @Column(name = "마을버스지급액")
    private Long PaymentAmount3;

    @jakarta.persistence.Id
    @Column(name = "일반수입보험료")
    private Long Premium5;

    @jakarta.persistence.Id
    @Column(name = "일반지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate4;

    @jakarta.persistence.Id
    @Column(name = "일반지급액")
    private Long PaymentAmount4;

    @jakarta.persistence.Id
    @Column(name = "영업손해율", precision = 18, scale = 3)
    private BigDecimal Rate2;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "본점", length = 50)
    private String colUnnamed5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String businessUnitCode2;
        private String businessUnitName;
        private String subBranchCode;
        private String subBranchName;
        private String teamCode;
        private String code;
        private String Name;
        private String commission2;
        private String colUnnamed;
        private String colUnnamed2;
        private Long Premium;
        private Long Premium2;
        private Long Performance2;
        private BigDecimal colUnnamed3;
        private String colUnnamed4;
        private BigDecimal PaymentRate;
        private Long KGA;
        private Long PaymentAmount;
        private BigDecimal TargetRate;
        private BigDecimal Rate;
        private Long Premium3;
        private BigDecimal PaymentRate2;
        private Long PaymentAmount2;
        private Long Premium4;
        private BigDecimal PaymentRate3;
        private Long PaymentAmount3;
        private Long Premium5;
        private BigDecimal PaymentRate4;
        private Long PaymentAmount4;
        private BigDecimal Rate2;
        private Long performanceCommission;
        private String colUnnamed5;
    }
}