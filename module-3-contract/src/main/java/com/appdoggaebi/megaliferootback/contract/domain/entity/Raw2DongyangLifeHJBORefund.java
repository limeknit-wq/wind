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
@Table(name = "RAW2_동양생명_해지법인환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeHJBORefund.Id.class)
public class Raw2DongyangLifeHJBORefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원번호", length = 50)
    private String recruitEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "환수사원번호", length = 50)
    private String refundEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "최종횟수", precision = 18, scale = 3)
    private BigDecimal colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월납보험료", precision = 18, scale = 3)
    private BigDecimal Premium;

    @jakarta.persistence.Id
    @Column(name = "환수환산Canp", precision = 18, scale = 3)
    private BigDecimal refundConversionCanp;

    @jakarta.persistence.Id
    @Column(name = "최종월도", precision = 18, scale = 3)
    private BigDecimal colUnnamed3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruitEmployeeNumber;
        private String refundEmployeeNumber;
        private String subBranchCode;
        private String productName;
        private BigDecimal colUnnamed;
        private String contract;
        private String colUnnamed2;
        private BigDecimal Premium;
        private BigDecimal refundConversionCanp;
        private BigDecimal colUnnamed3;
    }
}