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
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_교보생명_성과및고성과건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2KyoboLifePerformanceMGPerformancePerCase {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "본점코드", length = 50)
    private String Code;

    @Column(name = "본점명", length = 50)
    private String Name;

    @Column(name = "모집자", length = 50)
    private String recruiter;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "전략상품구분", length = 50)
    private String strategicProductType;

    @Column(name = "AM성과상품구분", length = 10)
    private String aMPerformanceProductType;

    @Column(name = "성과율", precision = 18, scale = 3)
    private BigDecimal performanceRate;

    @Column(name = "고성과율", precision = 18, scale = 3)
    private BigDecimal performanceRateAlt;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "고성과수수료")
    private Long performanceCommissionAlt;

    @Column(name = "회차")
    private Integer installment;

}