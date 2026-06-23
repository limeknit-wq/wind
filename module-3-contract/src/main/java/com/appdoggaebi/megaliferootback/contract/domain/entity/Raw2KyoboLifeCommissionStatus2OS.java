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
@Table(name = "RAW2_교보생명_수수료현황_임시")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeCommissionStatus2OS.Id.class)
public class Raw2KyoboLifeCommissionStatus2OS {

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 255)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 255)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 255)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "소속기관코드", length = 255)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "입사일자", length = 255)
    private String joinDate;

    @jakarta.persistence.Id
    @Column(name = "해촉일자", length = 255)
    private String dismissalDate;

    @jakarta.persistence.Id
    @Column(name = "퀄리티용후201406이후", columnDefinition = "float")
    private Double col201406;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String businessUnitCode;
        private String employeeName;
        private String employeeCode;
        private String Code;
        private String joinDate;
        private String dismissalDate;
        private Double col201406;
    }
}