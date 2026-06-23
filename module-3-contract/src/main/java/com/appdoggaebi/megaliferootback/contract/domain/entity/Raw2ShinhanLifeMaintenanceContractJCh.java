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

@Entity
@Table(name = "RAW2_신한생명_유지계약전체")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeMaintenanceContractJCh.Id.class)
public class Raw2ShinhanLifeMaintenanceContractJCh {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자인사번호", length = 50)
    private String collectorNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "모집당시환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드명", length = 50)
    private String contractDetailStatusCodeName;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "환산보험료2차년도")
    private Long convertedPremium2Year;

    @jakarta.persistence.Id
    @Column(name = "환산보험료3차년도")
    private Long convertedPremium3Year;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String insuranceContractNumber;
        private String recruiterNumber;
        private String collectorNumber;
        private String contractDate;
        private Integer paymentInstallment;
        private Long totalPremium;
        private Long ConvertedPremium;
        private String contractDetailStatusCodeName;
        private Long convertedPremium1Year;
        private Long convertedPremium2Year;
        private Long convertedPremium3Year;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}