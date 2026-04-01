package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_MMC_관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionMMCManagement.Id.class)
public class PromotionMMCManagement {

    @jakarta.persistence.Id
    @Column(name = "달성년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "Grade", length = 2)
    private String grade;

    @Column(name = "Point")
    private Long point;

    @Column(name = "통산유지율", precision = 5, scale = 2)
    private BigDecimal MaintenanceRate;

    @Column(name = "영윤위결과", length = 10)
    private String Result;

    @Column(name = "남은점수_MMC")
    private Long MMC;

    @Column(name = "남은점수_DMMC")
    private Long DMMC;

    @Column(name = "남은점수_COT")
    private Long COT;

    @Column(name = "남은점수_TOT")
    private Long TOT;

    @Column(name = "남은점수_235MDRT")
    private Long col235MDRT;

    @Column(name = "비고", length = 500)
    private String remarks;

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
        private String grade;
    }
}