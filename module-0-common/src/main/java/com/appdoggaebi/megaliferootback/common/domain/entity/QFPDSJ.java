package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "QFP대상자$$")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(QFPDSJ.Id.class)
public class QFPDSJ {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 255)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준반기", length = 255)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 255)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "위촉차월")
    private Integer commission2;

    @jakarta.persistence.Id
    @Column(name = "월평균NMC", length = 255)
    private String NMC;

    @jakarta.persistence.Id
    @Column(name = "유지율", columnDefinition = "float")
    private Double maintenanceRate;

    @jakarta.persistence.Id
    @Column(name = "영윤위결과", length = 255)
    private String Result;

    @jakarta.persistence.Id
    @Column(name = "QFP대상여부", length = 255)
    private String qFPYn;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String employeeCode;
        private Integer commission2;
        private String NMC;
        private Double maintenanceRate;
        private String Result;
        private String qFPYn;
    }
}