package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_유지규정_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentMaintenanceRuleMegaF {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "센터", length = 10)
    private String colUnnamed;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "규정타입", length = 20)
    private String rule;

    @Column(name = "규정타입적용", length = 1)
    private String rule2;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "상품구분", length = 20)
    private String productType;

    @Column(name = "납입시작")
    private Integer paymentStart;

    @Column(name = "납입종료")
    private Integer paymentEnd;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "지급기준", length = 20)
    private String paymentBasis;

    @Column(name = "수수료직급", length = 10)
    private String commissionPositionGrade;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "총지급회차")
    private Integer totalPaymentInstallment;

    @Column(name = "총지급율", precision = 8, scale = 3)
    private BigDecimal totalPaymentRate;

    @Column(name = "선지급월")
    private Integer advancePaymentMonth;

    @Column(name = "연체", precision = 8, scale = 3)
    private BigDecimal overdue;

    @Column(name = "수금이관", precision = 8, scale = 3)
    private BigDecimal collectionTransfer;

    @Column(name = "보험보증", length = 1)
    private String insuranceGuarantee;

    @Column(name = "초회수수료율", precision = 8, scale = 3)
    private BigDecimal firstCommissionRate;

    @Column(name = "초회지급기준", length = 20)
    private String firstPaymentBasis;

    @Column(name = "지급율01", precision = 8, scale = 3)
    private BigDecimal paymentRate01;

    @Column(name = "지급율02", precision = 8, scale = 3)
    private BigDecimal paymentRate02;

    @Column(name = "지급율03", precision = 8, scale = 3)
    private BigDecimal paymentRate03;

    @Column(name = "지급율04", precision = 8, scale = 3)
    private BigDecimal paymentRate04;

    @Column(name = "지급율05", precision = 8, scale = 3)
    private BigDecimal paymentRate05;

    @Column(name = "지급율06", precision = 8, scale = 3)
    private BigDecimal paymentRate06;

    @Column(name = "지급율07", precision = 8, scale = 3)
    private BigDecimal paymentRate07;

    @Column(name = "지급율08", precision = 8, scale = 3)
    private BigDecimal paymentRate08;

    @Column(name = "지급율09", precision = 8, scale = 3)
    private BigDecimal paymentRate09;

    @Column(name = "지급율10", precision = 8, scale = 3)
    private BigDecimal paymentRate10;

    @Column(name = "지급율11", precision = 8, scale = 3)
    private BigDecimal paymentRate11;

    @Column(name = "지급율12", precision = 8, scale = 3)
    private BigDecimal paymentRate12;

    @Column(name = "지급율13", precision = 8, scale = 3)
    private BigDecimal paymentRate13;

    @Column(name = "지급율14", precision = 8, scale = 3)
    private BigDecimal paymentRate14;

    @Column(name = "지급율15", precision = 8, scale = 3)
    private BigDecimal paymentRate15;

    @Column(name = "지급율16", precision = 8, scale = 3)
    private BigDecimal paymentRate16;

    @Column(name = "지급율17", precision = 8, scale = 3)
    private BigDecimal paymentRate17;

    @Column(name = "지급율18", precision = 8, scale = 3)
    private BigDecimal paymentRate18;

    @Column(name = "지급율19", precision = 8, scale = 3)
    private BigDecimal paymentRate19;

    @Column(name = "지급율20", precision = 8, scale = 3)
    private BigDecimal paymentRate20;

    @Column(name = "지급율21", precision = 8, scale = 3)
    private BigDecimal paymentRate21;

    @Column(name = "지급율22", precision = 8, scale = 3)
    private BigDecimal paymentRate22;

    @Column(name = "지급율23", precision = 8, scale = 3)
    private BigDecimal paymentRate23;

    @Column(name = "지급율24", precision = 8, scale = 3)
    private BigDecimal paymentRate24;

    @Column(name = "지급율25", precision = 8, scale = 3)
    private BigDecimal paymentRate25;

    @Column(name = "지급율26", precision = 8, scale = 3)
    private BigDecimal paymentRate26;

    @Column(name = "지급율27", precision = 8, scale = 3)
    private BigDecimal paymentRate27;

    @Column(name = "지급율28", precision = 8, scale = 3)
    private BigDecimal paymentRate28;

    @Column(name = "지급율29", precision = 8, scale = 3)
    private BigDecimal paymentRate29;

    @Column(name = "지급율30", precision = 8, scale = 3)
    private BigDecimal paymentRate30;

    @Column(name = "지급율31", precision = 8, scale = 3)
    private BigDecimal paymentRate31;

    @Column(name = "지급율32", precision = 8, scale = 3)
    private BigDecimal paymentRate32;

    @Column(name = "지급율33", precision = 8, scale = 3)
    private BigDecimal paymentRate33;

    @Column(name = "지급율34", precision = 8, scale = 3)
    private BigDecimal paymentRate34;

    @Column(name = "지급율35", precision = 8, scale = 3)
    private BigDecimal paymentRate35;

    @Column(name = "지급율36", precision = 8, scale = 3)
    private BigDecimal paymentRate36;

    @Column(name = "지급율37", precision = 8, scale = 3)
    private BigDecimal paymentRate37;

    @Column(name = "지급율38", precision = 8, scale = 3)
    private BigDecimal paymentRate38;

    @Column(name = "지급율39", precision = 8, scale = 3)
    private BigDecimal paymentRate39;

    @Column(name = "지급율40", precision = 8, scale = 3)
    private BigDecimal paymentRate40;

    @Column(name = "지급율41", precision = 8, scale = 3)
    private BigDecimal paymentRate41;

    @Column(name = "지급율42", precision = 8, scale = 3)
    private BigDecimal paymentRate42;

    @Column(name = "지급율43", precision = 8, scale = 3)
    private BigDecimal paymentRate43;

    @Column(name = "지급율44", precision = 8, scale = 3)
    private BigDecimal paymentRate44;

    @Column(name = "지급율45", precision = 8, scale = 3)
    private BigDecimal paymentRate45;

    @Column(name = "지급율46", precision = 8, scale = 3)
    private BigDecimal paymentRate46;

    @Column(name = "지급율47", precision = 8, scale = 3)
    private BigDecimal paymentRate47;

    @Column(name = "지급율48", precision = 8, scale = 3)
    private BigDecimal paymentRate48;

    @Column(name = "지급율49", precision = 8, scale = 3)
    private BigDecimal paymentRate49;

    @Column(name = "지급율50", precision = 8, scale = 3)
    private BigDecimal paymentRate50;

    @Column(name = "지급율51", precision = 8, scale = 3)
    private BigDecimal paymentRate51;

    @Column(name = "지급율52", precision = 8, scale = 3)
    private BigDecimal paymentRate52;

    @Column(name = "지급율53", precision = 8, scale = 3)
    private BigDecimal paymentRate53;

    @Column(name = "지급율54", precision = 8, scale = 3)
    private BigDecimal paymentRate54;

    @Column(name = "지급율55", precision = 8, scale = 3)
    private BigDecimal paymentRate55;

    @Column(name = "지급율56", precision = 8, scale = 3)
    private BigDecimal paymentRate56;

    @Column(name = "지급율57", precision = 8, scale = 3)
    private BigDecimal paymentRate57;

    @Column(name = "지급율58", precision = 8, scale = 3)
    private BigDecimal paymentRate58;

    @Column(name = "지급율59", precision = 8, scale = 3)
    private BigDecimal paymentRate59;

    @Column(name = "지급율60", precision = 8, scale = 3)
    private BigDecimal paymentRate60;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}