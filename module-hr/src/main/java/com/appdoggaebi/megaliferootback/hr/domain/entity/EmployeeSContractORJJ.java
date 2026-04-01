package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_신계약입력정지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSContractORJJ.Id.class)
public class EmployeeSContractORJJ {

    @jakarta.persistence.Id
    @Column(name = "적용년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "입력정지_사유", length = 2)
    private String colUnnamed2;

    @Column(name = "입력정지_시작일자", length = 8)
    private String StartDate;

    @Column(name = "입력정지_종료일자", length = 8)
    private String EndDate;

    @Column(name = "유지율", length = 10)
    private String maintenanceRate;

    @Column(name = "유지율1", precision = 5, scale = 1)
    private BigDecimal maintenanceRate1;

    @Column(name = "유지율2", precision = 5, scale = 1)
    private BigDecimal maintenanceRate2;

    @Column(name = "미환수수당")
    private Integer unrecovered;

    @Column(name = "영윤희결과", length = 1)
    private String Result;

    @Column(name = "입력정지_작업자", length = 10)
    private String Worker;

    @Column(name = "입력해지_사유", length = 2)
    private String colUnnamed3;

    @Column(name = "입력해지_적용일자", length = 8)
    private String ApplyDate;

    @Column(name = "입력해지_작업자", length = 10)
    private String Worker2;

    @Column(name = "등록구분", length = 3)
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
        private String colUnnamed;
        private String employeeCode;
        private String colUnnamed2;
    }
}