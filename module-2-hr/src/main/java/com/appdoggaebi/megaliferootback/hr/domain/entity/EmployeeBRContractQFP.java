package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_블루계약_QFP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBRContractQFP.Id.class)
public class EmployeeBRContractQFP {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준반기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "위촉차월")
    private Integer commission2;

    @Column(name = "월평균NMC")
    private Long NMC;

    @Column(name = "유지율", precision = 5, scale = 2)
    private BigDecimal maintenanceRate;

    @Column(name = "영윤위결과", length = 1)
    private String Result;

    @Column(name = "QFP대상여부", length = 1)
    private String qFPYn;

    @Column(name = "등록구분", length = 1)
    private String registrationCategory;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String employeeCode;
    }
}