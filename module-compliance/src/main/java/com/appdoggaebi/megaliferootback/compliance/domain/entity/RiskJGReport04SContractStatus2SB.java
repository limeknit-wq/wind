package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_04_신계약현황_손보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport04SContractStatus2SB.Id.class)
public class RiskJGReport04SContractStatus2SB {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "일반건수")
    private Integer Count;

    @Column(name = "일반금액")
    private Long Amount;

    @Column(name = "장기건수")
    private Integer Count2;

    @Column(name = "장기금액")
    private Long Amount2;

    @Column(name = "자차건수")
    private Integer ownVehicleCount;

    @Column(name = "자차금액")
    private Long ownVehicleAmount;

    @Column(name = "합계건수")
    private Integer totalCount;

    @Column(name = "합계금액")
    private Long totalAmount;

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