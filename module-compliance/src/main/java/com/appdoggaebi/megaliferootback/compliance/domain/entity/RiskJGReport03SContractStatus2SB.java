package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_03_신계약현황_생보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport03SContractStatus2SB.Id.class)
public class RiskJGReport03SContractStatus2SB {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "신계약건수")
    private Integer newContractCount;

    @Column(name = "신계약금액")
    private Long ContractAmount;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String insuranceCompanyCode;
    }
}