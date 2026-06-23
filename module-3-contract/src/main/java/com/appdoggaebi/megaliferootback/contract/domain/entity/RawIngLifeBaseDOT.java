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
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_ING생명_기초데이터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawIngLifeBaseDOT.Id.class)
public class RawIngLifeBaseDOT {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "원장마감년월", length = 10)
    private String ClosingMonth;

    @Column(name = "대리점코드", length = 10)
    private String Code;

    @Column(name = "대리점", length = 50)
    private String colUnnamed;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "수수료구분", length = 30)
    private String commissionType;

    @Column(name = "모집FC코드", length = 20)
    private String FCCode;

    @Column(name = "모집FC", length = 30)
    private String FC;

    @Column(name = "수금FC코드", length = 20)
    private String FCCode2;

    @Column(name = "수금FC", length = 30)
    private String FC2;

    @Column(name = "대체여부", length = 10)
    private String Yn;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "최종납입월", length = 10)
    private String colUnnamed2;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "납입상태", length = 10)
    private String Status;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "세부계약상태", length = 50)
    private String contractStatusAlt;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "CMIP")
    private Long cmip;

    @Column(name = "CANP")
    private Long canp;

    @Column(name = "정산CANP")
    private Long settlementCANP;

    @Column(name = "보증코드", length = 10)
    private String guaranteeCode;

    @Column(name = "상품버전코드", length = 10)
    private String productCode;

    @Column(name = "상품", length = 100)
    private String product;

    @Column(name = "환산율", precision = 10, scale = 4)
    private BigDecimal conversionRate;

    @Column(name = "모집수수료Rate", precision = 10, scale = 4)
    private BigDecimal CommissionRate;

    @Column(name = "선지급유형", length = 20)
    private String advancePaymentType;

    @Column(name = "연도별지급율", precision = 10, scale = 4)
    private BigDecimal yearValueByPaymentRate;

    @Column(name = "최대환수예상액")
    private Long Refund;

    @Column(name = "잔여모집수수료")
    private Long remainingCommission;

    @Column(name = "모집수수료선지급금")
    private Long CommissionAdvancePayment;

    @Column(name = "모집수수료0112")
    private Long Commission0112;

    @Column(name = "모집수수료1324")
    private Long Commission1324;

    @Column(name = "모집수수료2536")
    private Long Commission2536;

    @Column(name = "모집수수료환수")
    private Long CommissionRefund;

    @Column(name = "계약서비스수수료")
    private Long contractCommission;

    @Column(name = "수수료")
    private Long commission;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}