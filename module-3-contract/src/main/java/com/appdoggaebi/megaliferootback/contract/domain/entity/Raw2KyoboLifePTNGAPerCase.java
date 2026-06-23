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
@Table(name = "RAW2_교보생명_파트너GA건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2KyoboLifePTNGAPerCase {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "본점코드", length = 50)
    private String Code;

    @Column(name = "본점명", length = 50)
    private String Name;

    @Column(name = "모집자", length = 50)
    private String recruiter;

    @Column(name = "모집자조직코드", length = 50)
    private String recruiterOrganizationCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "전략상품구분", length = 50)
    private String strategicProductType;

    @Column(name = "지급회차")
    private Long paymentInstallment;

    @Column(name = "성과상품구분", length = 10)
    private String performanceProductType;

    @Column(name = "파트너지급율", precision = 18, scale = 3)
    private BigDecimal PaymentRate;

    @Column(name = "파트너GA수수료")
    private Long GACommission;

    @Column(name = "회차")
    private Integer installment;

}