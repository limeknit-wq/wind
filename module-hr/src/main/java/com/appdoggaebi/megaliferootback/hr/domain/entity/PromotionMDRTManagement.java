package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_MDRT_관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionMDRTManagement.Id.class)
public class PromotionMDRTManagement {

    @jakarta.persistence.Id
    @Column(name = "달성년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "Grade", length = 1)
    private String grade;

    @Column(name = "NMC")
    private Long nmc;

    @Column(name = "FYC")
    private Long fyc;

    @Column(name = "FYP")
    private Long fyp;

    @Column(name = "AGI")
    private Long agi;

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