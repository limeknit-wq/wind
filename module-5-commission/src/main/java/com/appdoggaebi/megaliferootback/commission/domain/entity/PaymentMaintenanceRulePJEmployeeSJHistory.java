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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_유지규정_표준_사원_삭제이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaymentMaintenanceRulePJEmployeeSJHistory.Id.class)
public class PaymentMaintenanceRulePJEmployeeSJHistory {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "상품보종", length = 20)
    private String productInsuranceType;

    @jakarta.persistence.Id
    @Column(name = "납입시작")
    private Integer paymentStart;

    @jakarta.persistence.Id
    @Column(name = "납입종료")
    private Integer paymentEnd;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 20)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "지급기준", length = 20)
    private String paymentBasis;

    @jakarta.persistence.Id
    @Column(name = "수수료직급", length = 10)
    private String commissionPositionGrade;

    @jakarta.persistence.Id
    @Column(name = "지급제한일자", length = 8)
    private String paymentDateValue;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "총지급율", precision = 18, scale = 3)
    private BigDecimal totalPaymentRate;

    @jakarta.persistence.Id
    @Column(name = "선지급월")
    private Integer advancePaymentMonth;

    @jakarta.persistence.Id
    @Column(name = "연체", precision = 18, scale = 3)
    private BigDecimal overdue;

    @jakarta.persistence.Id
    @Column(name = "수금이관", precision = 18, scale = 3)
    private BigDecimal collectionTransfer;

    @jakarta.persistence.Id
    @Column(name = "보험보증", length = 1)
    private String insuranceGuarantee;

    @jakarta.persistence.Id
    @Column(name = "초회지급기준", length = 20)
    private String firstPaymentBasis;

    @jakarta.persistence.Id
    @Column(name = "조정율기준", length = 20)
    private String adjustmentRateStandard;

    @jakarta.persistence.Id
    @Column(name = "보험사규정적용여부", length = 1)
    private String insuranceCompanyRuleYn;

    @jakarta.persistence.Id
    @Column(name = "적립율")
    private Integer accumulationRate;

    @jakarta.persistence.Id
    @Column(name = "지급율01", precision = 18, scale = 3)
    private BigDecimal paymentRate01;

    @jakarta.persistence.Id
    @Column(name = "지급율02", precision = 18, scale = 3)
    private BigDecimal paymentRate02;

    @jakarta.persistence.Id
    @Column(name = "지급율03", precision = 18, scale = 3)
    private BigDecimal paymentRate03;

    @jakarta.persistence.Id
    @Column(name = "지급율04", precision = 18, scale = 3)
    private BigDecimal paymentRate04;

    @jakarta.persistence.Id
    @Column(name = "지급율05", precision = 18, scale = 3)
    private BigDecimal paymentRate05;

    @jakarta.persistence.Id
    @Column(name = "지급율06", precision = 18, scale = 3)
    private BigDecimal paymentRate06;

    @jakarta.persistence.Id
    @Column(name = "지급율07", precision = 18, scale = 3)
    private BigDecimal paymentRate07;

    @jakarta.persistence.Id
    @Column(name = "지급율08", precision = 18, scale = 3)
    private BigDecimal paymentRate08;

    @jakarta.persistence.Id
    @Column(name = "지급율09", precision = 18, scale = 3)
    private BigDecimal paymentRate09;

    @jakarta.persistence.Id
    @Column(name = "지급율10", precision = 18, scale = 3)
    private BigDecimal paymentRate10;

    @jakarta.persistence.Id
    @Column(name = "지급율11", precision = 18, scale = 3)
    private BigDecimal paymentRate11;

    @jakarta.persistence.Id
    @Column(name = "지급율12", precision = 18, scale = 3)
    private BigDecimal paymentRate12;

    @jakarta.persistence.Id
    @Column(name = "지급율13", precision = 18, scale = 3)
    private BigDecimal paymentRate13;

    @jakarta.persistence.Id
    @Column(name = "지급율14", precision = 18, scale = 3)
    private BigDecimal paymentRate14;

    @jakarta.persistence.Id
    @Column(name = "지급율15", precision = 18, scale = 3)
    private BigDecimal paymentRate15;

    @jakarta.persistence.Id
    @Column(name = "지급율16", precision = 18, scale = 3)
    private BigDecimal paymentRate16;

    @jakarta.persistence.Id
    @Column(name = "지급율17", precision = 18, scale = 3)
    private BigDecimal paymentRate17;

    @jakarta.persistence.Id
    @Column(name = "지급율18", precision = 18, scale = 3)
    private BigDecimal paymentRate18;

    @jakarta.persistence.Id
    @Column(name = "지급율19", precision = 18, scale = 3)
    private BigDecimal paymentRate19;

    @jakarta.persistence.Id
    @Column(name = "지급율20", precision = 18, scale = 3)
    private BigDecimal paymentRate20;

    @jakarta.persistence.Id
    @Column(name = "지급율21", precision = 18, scale = 3)
    private BigDecimal paymentRate21;

    @jakarta.persistence.Id
    @Column(name = "지급율22", precision = 18, scale = 3)
    private BigDecimal paymentRate22;

    @jakarta.persistence.Id
    @Column(name = "지급율23", precision = 18, scale = 3)
    private BigDecimal paymentRate23;

    @jakarta.persistence.Id
    @Column(name = "지급율24", precision = 18, scale = 3)
    private BigDecimal paymentRate24;

    @jakarta.persistence.Id
    @Column(name = "지급율25", precision = 18, scale = 3)
    private BigDecimal paymentRate25;

    @jakarta.persistence.Id
    @Column(name = "지급율26", precision = 18, scale = 3)
    private BigDecimal paymentRate26;

    @jakarta.persistence.Id
    @Column(name = "지급율27", precision = 18, scale = 3)
    private BigDecimal paymentRate27;

    @jakarta.persistence.Id
    @Column(name = "지급율28", precision = 18, scale = 3)
    private BigDecimal paymentRate28;

    @jakarta.persistence.Id
    @Column(name = "지급율29", precision = 18, scale = 3)
    private BigDecimal paymentRate29;

    @jakarta.persistence.Id
    @Column(name = "지급율30", precision = 18, scale = 3)
    private BigDecimal paymentRate30;

    @jakarta.persistence.Id
    @Column(name = "지급율31", precision = 18, scale = 3)
    private BigDecimal paymentRate31;

    @jakarta.persistence.Id
    @Column(name = "지급율32", precision = 18, scale = 3)
    private BigDecimal paymentRate32;

    @jakarta.persistence.Id
    @Column(name = "지급율33", precision = 18, scale = 3)
    private BigDecimal paymentRate33;

    @jakarta.persistence.Id
    @Column(name = "지급율34", precision = 18, scale = 3)
    private BigDecimal paymentRate34;

    @jakarta.persistence.Id
    @Column(name = "지급율35", precision = 18, scale = 3)
    private BigDecimal paymentRate35;

    @jakarta.persistence.Id
    @Column(name = "지급율36", precision = 18, scale = 3)
    private BigDecimal paymentRate36;

    @jakarta.persistence.Id
    @Column(name = "지급율37", precision = 18, scale = 3)
    private BigDecimal paymentRate37;

    @jakarta.persistence.Id
    @Column(name = "지급율38", precision = 18, scale = 3)
    private BigDecimal paymentRate38;

    @jakarta.persistence.Id
    @Column(name = "지급율39", precision = 18, scale = 3)
    private BigDecimal paymentRate39;

    @jakarta.persistence.Id
    @Column(name = "지급율40", precision = 18, scale = 3)
    private BigDecimal paymentRate40;

    @jakarta.persistence.Id
    @Column(name = "지급율41", precision = 18, scale = 3)
    private BigDecimal paymentRate41;

    @jakarta.persistence.Id
    @Column(name = "지급율42", precision = 18, scale = 3)
    private BigDecimal paymentRate42;

    @jakarta.persistence.Id
    @Column(name = "지급율43", precision = 18, scale = 3)
    private BigDecimal paymentRate43;

    @jakarta.persistence.Id
    @Column(name = "지급율44", precision = 18, scale = 3)
    private BigDecimal paymentRate44;

    @jakarta.persistence.Id
    @Column(name = "지급율45", precision = 18, scale = 3)
    private BigDecimal paymentRate45;

    @jakarta.persistence.Id
    @Column(name = "지급율46", precision = 18, scale = 3)
    private BigDecimal paymentRate46;

    @jakarta.persistence.Id
    @Column(name = "지급율47", precision = 18, scale = 3)
    private BigDecimal paymentRate47;

    @jakarta.persistence.Id
    @Column(name = "지급율48", precision = 18, scale = 3)
    private BigDecimal paymentRate48;

    @jakarta.persistence.Id
    @Column(name = "지급율49", precision = 18, scale = 3)
    private BigDecimal paymentRate49;

    @jakarta.persistence.Id
    @Column(name = "지급율50", precision = 18, scale = 3)
    private BigDecimal paymentRate50;

    @jakarta.persistence.Id
    @Column(name = "지급율51", precision = 18, scale = 3)
    private BigDecimal paymentRate51;

    @jakarta.persistence.Id
    @Column(name = "지급율52", precision = 18, scale = 3)
    private BigDecimal paymentRate52;

    @jakarta.persistence.Id
    @Column(name = "지급율53", precision = 18, scale = 3)
    private BigDecimal paymentRate53;

    @jakarta.persistence.Id
    @Column(name = "지급율54", precision = 18, scale = 3)
    private BigDecimal paymentRate54;

    @jakarta.persistence.Id
    @Column(name = "지급율55", precision = 18, scale = 3)
    private BigDecimal paymentRate55;

    @jakarta.persistence.Id
    @Column(name = "지급율56", precision = 18, scale = 3)
    private BigDecimal paymentRate56;

    @jakarta.persistence.Id
    @Column(name = "지급율57", precision = 18, scale = 3)
    private BigDecimal paymentRate57;

    @jakarta.persistence.Id
    @Column(name = "지급율58", precision = 18, scale = 3)
    private BigDecimal paymentRate58;

    @jakarta.persistence.Id
    @Column(name = "지급율59", precision = 18, scale = 3)
    private BigDecimal paymentRate59;

    @jakarta.persistence.Id
    @Column(name = "지급율60", precision = 18, scale = 3)
    private BigDecimal paymentRate60;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @jakarta.persistence.Id
    @Column(name = "규정번호", length = 100)
    private String ruleNumber;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 15)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String insuranceCompanyType;
        private String productInsuranceType;
        private Integer paymentStart;
        private Integer paymentEnd;
        private String paymentCycle;
        private String productCode;
        private String productName;
        private String paymentBasis;
        private String commissionPositionGrade;
        private String paymentDateValue;
        private String startDate;
        private String endDate;
        private Integer totalPaymentInstallment;
        private BigDecimal totalPaymentRate;
        private Integer advancePaymentMonth;
        private BigDecimal overdue;
        private BigDecimal collectionTransfer;
        private String insuranceGuarantee;
        private String firstPaymentBasis;
        private String adjustmentRateStandard;
        private String insuranceCompanyRuleYn;
        private Integer accumulationRate;
        private BigDecimal paymentRate01;
        private BigDecimal paymentRate02;
        private BigDecimal paymentRate03;
        private BigDecimal paymentRate04;
        private BigDecimal paymentRate05;
        private BigDecimal paymentRate06;
        private BigDecimal paymentRate07;
        private BigDecimal paymentRate08;
        private BigDecimal paymentRate09;
        private BigDecimal paymentRate10;
        private BigDecimal paymentRate11;
        private BigDecimal paymentRate12;
        private BigDecimal paymentRate13;
        private BigDecimal paymentRate14;
        private BigDecimal paymentRate15;
        private BigDecimal paymentRate16;
        private BigDecimal paymentRate17;
        private BigDecimal paymentRate18;
        private BigDecimal paymentRate19;
        private BigDecimal paymentRate20;
        private BigDecimal paymentRate21;
        private BigDecimal paymentRate22;
        private BigDecimal paymentRate23;
        private BigDecimal paymentRate24;
        private BigDecimal paymentRate25;
        private BigDecimal paymentRate26;
        private BigDecimal paymentRate27;
        private BigDecimal paymentRate28;
        private BigDecimal paymentRate29;
        private BigDecimal paymentRate30;
        private BigDecimal paymentRate31;
        private BigDecimal paymentRate32;
        private BigDecimal paymentRate33;
        private BigDecimal paymentRate34;
        private BigDecimal paymentRate35;
        private BigDecimal paymentRate36;
        private BigDecimal paymentRate37;
        private BigDecimal paymentRate38;
        private BigDecimal paymentRate39;
        private BigDecimal paymentRate40;
        private BigDecimal paymentRate41;
        private BigDecimal paymentRate42;
        private BigDecimal paymentRate43;
        private BigDecimal paymentRate44;
        private BigDecimal paymentRate45;
        private BigDecimal paymentRate46;
        private BigDecimal paymentRate47;
        private BigDecimal paymentRate48;
        private BigDecimal paymentRate49;
        private BigDecimal paymentRate50;
        private BigDecimal paymentRate51;
        private BigDecimal paymentRate52;
        private BigDecimal paymentRate53;
        private BigDecimal paymentRate54;
        private BigDecimal paymentRate55;
        private BigDecimal paymentRate56;
        private BigDecimal paymentRate57;
        private BigDecimal paymentRate58;
        private BigDecimal paymentRate59;
        private BigDecimal paymentRate60;
        private String category;
        private String endType;
        private String ruleNumber;
        private String registrar;
        private LocalDateTime systemDate;
    }
}