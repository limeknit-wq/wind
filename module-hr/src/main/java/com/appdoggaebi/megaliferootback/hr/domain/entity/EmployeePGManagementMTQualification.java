package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_평가관리_멘토자격")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeePGManagementMTQualification.Id.class)
public class EmployeePGManagementMTQualification {

    @jakarta.persistence.Id
    @Column(name = "평가년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "평가반기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "대상사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "위촉차월")
    private Integer commission2;

    @Column(name = "멘토위임차월")
    private Integer colUnnamed2;

    @Column(name = "본인NMC")
    private Long NMC;

    @Column(name = "멘티인정NMC")
    private Long NMC2;

    @Column(name = "본인신인NC")
    private Long NC;

    @Column(name = "멘티인정신인NC")
    private Long NC2;

    @Column(name = "전체NMC")
    private Long NMC3;

    @Column(name = "유지율", precision = 5, scale = 2)
    private BigDecimal maintenanceRate;

    @Column(name = "당기평가결과", length = 1)
    private String Result;

    @Column(name = "직전평가결과", length = 1)
    private String Result2;

    @Column(name = "결과반영여부", length = 2)
    private String resultYn;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "시작년월", length = 6)
    private String colUnnamed3;

    @Column(name = "임시평가결과", length = 2)
    private String Result3;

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
        private String colUnnamed;
        private String EmployeeCode;
    }
}