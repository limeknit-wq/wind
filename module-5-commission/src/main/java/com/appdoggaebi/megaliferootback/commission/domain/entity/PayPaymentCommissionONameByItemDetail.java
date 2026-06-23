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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_지급수수료_인명별항목_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPaymentCommissionONameByItemDetail.Id.class)
public class PayPaymentCommissionONameByItemDetail {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "기여자사원코드", length = 10)
    private String employeeCodeAlt;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "지급액", columnDefinition = "float")
    private Double paymentAmount;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "NMC", columnDefinition = "float")
    private Double nmc;

    @Column(name = "성적이월없는NMC", columnDefinition = "float")
    private Double NMC;

    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

    @Column(name = "해촉일자", length = 8)
    private String dismissalDate;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "MP지급대상자", length = 1)
    private String mPPayment;

    @Column(name = "지급대상자", length = 1)
    private String payment2;

    @Column(name = "MP직책코드", length = 10)
    private String mPPositionCode;

    @Column(name = "MP직급코드", length = 10)
    private String mPPositionGradeCode;

    @Column(name = "MP발령년월", length = 10)
    private String mP;

    @Column(name = "직책차월수")
    private Integer colUnnamed;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String commissionCode;
        private String employeeCode;
    }
}