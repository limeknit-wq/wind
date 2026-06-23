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
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_기타공제_엑셀")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawEtcDeductionOS.Id.class)
public class RawEtcDeductionOS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "이행보증보험료공제")
    private Long GuaranteePremiumDeduction;

    @Column(name = "지원보증보험료공제")
    private Long GuaranteePremiumDeduction2;

    @Column(name = "신원보증보험료공제")
    private Long GuaranteePremiumDeduction3;

    @Column(name = "SCC")
    private Long scc;

    @Column(name = "손보_응시등록수수료")
    private Long RegistrationCommission;

    @Column(name = "미환수상환액")
    private Long unrecovered;

    @Column(name = "정착지원수수료회입")
    private Long Commission;

    @Column(name = "시책물품회입")
    private Long colUnnamed;

    @Column(name = "민영보험공제")
    private Long InsuranceDeduction;

    @Column(name = "APP보험료공제")
    private Long aPPPremiumDeduction;

    @Column(name = "MDRT등록비공제")
    private Long mDRTRegistrationDeduction;

    @Column(name = "연말정산공제")
    private Long SettlementDeduction;

    @Column(name = "산재보험공제")
    private Long InsuranceDeduction2;

    @Column(name = "FP컨퍼런스")
    private Long fP;

    @Column(name = "채권압류금액공제")
    private Long bondSeizureAmountDeduction;

    @Column(name = "한국기업데이터")
    private Long colUnnamed2;

    @Column(name = "학자금상환")
    private Long colUnnamed3;

    @Column(name = "VIP_세미나")
    private Long vIP;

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
        private Long serialNumber;
        private String payment;
    }
}