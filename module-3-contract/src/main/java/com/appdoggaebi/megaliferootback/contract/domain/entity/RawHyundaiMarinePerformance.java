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
@Table(name = "RAW_현대해상_성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawHyundaiMarinePerformance.Id.class)
public class RawHyundaiMarinePerformance {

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

    @Column(name = "개시일", length = 10)
    private String colUnnamed;

    @Column(name = "취급자코드", length = 30)
    private String Code;

    @Column(name = "취급자명", length = 30)
    private String Name;

    @Column(name = "자모대리점구분", length = 10)
    private String Category;

    @Column(name = "자모대리점명", length = 50)
    private String Name2;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "보종", length = 10)
    private String insuranceType;

    @Column(name = "보종명", length = 200)
    private String insuranceTypeName;

    @Column(name = "지급율", precision = 10, scale = 4)
    private BigDecimal paymentRate;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "영수보험료")
    private Long Premium;

    @Column(name = "월납수정")
    private Long colUnnamed2;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "지급액한도")
    private Long paymentAmount2;

    @Column(name = "환수액")
    private Long refund;

    @Column(name = "처리", length = 10)
    private String processing;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정율", length = 10)
    private String Rate;

    @Column(name = "보장부분_보험료")
    private Long Premium2;

    @Column(name = "보장부분_환산")
    private Long Conversion;

    @Column(name = "적립부분_보험료")
    private Long accumulation_Premium;

    @Column(name = "적립부분_환산")
    private Long accumulation_Conversion;

    @Column(name = "실손부분_보험료")
    private Long Premium3;

    @Column(name = "실손부분_환산")
    private Long Conversion2;

    @Column(name = "실손부분_지급율", precision = 10, scale = 4)
    private BigDecimal paymentRateAlt;

    @Column(name = "실손부분_지급액")
    private Long paymentAmountAlt;

    @Column(name = "GATYPE", length = 20)
    private String gatype;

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