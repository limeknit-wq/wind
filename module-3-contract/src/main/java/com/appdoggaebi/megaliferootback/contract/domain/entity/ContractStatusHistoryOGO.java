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
@Table(name = "계약상태이력_이관용")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractStatusHistoryOGO.Id.class)
public class ContractStatusHistoryOGO {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "계약상세상태", length = 50)
    private String contractDetailStatus;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "실납입보험료")
    private Long actualPaidPremium;

    @Column(name = "보험사환산P_1차년도")
    private Long insurerConvertedP1stYear;

    @Column(name = "보험사환산P_2차년도")
    private Long insurerConvertedP2ndYear;

    @Column(name = "보험사환산P_3차년도")
    private Long insurerConvertedP3rdYear;

    @Column(name = "환산P_1차년도")
    private Long convertedP1stYear;

    @Column(name = "환산P_2차년도")
    private Long convertedP2ndYear;

    @Column(name = "환산P_3차년도")
    private Long convertedP3rdYear;

    @Column(name = "MC_1차년도")
    private Long mc1stYear;

    @Column(name = "MC_2차년도")
    private Long mc2ndYear;

    @Column(name = "MC_3차년도")
    private Long mc3rdYear;

    @Column(name = "변경구분", length = 50)
    private String changeType;

    @Column(name = "계약상태_원수사", length = 50)
    private String contractStatusInsurer;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private String startDate;
        private String endDate;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}