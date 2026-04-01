package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_휴가이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHGHistory.Id.class)
public class EmployeeHGHistory {

    @jakarta.persistence.Id
    @Column(name = "대상년도", length = 6)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "연차", precision = 4, scale = 1)
    private BigDecimal colUnnamed;

    @Column(name = "사용연차", precision = 4, scale = 1)
    private BigDecimal colUnnamed2;

    @Column(name = "복리", precision = 4, scale = 1)
    private BigDecimal colUnnamed3;

    @Column(name = "사용복리", precision = 4, scale = 1)
    private BigDecimal colUnnamed4;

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
        private String Year;
        private String employeeCode;
    }
}