package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_제재이력관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSanctionHistoryManagement.Id.class)
public class EmployeeSanctionHistoryManagement {

    @jakarta.persistence.Id
    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "제재기관구분", length = 10)
    private String sanctionCategory;

    @Column(name = "제재기관코드", length = 10)
    private String sanctionCode;

    @Column(name = "원심_일련번호")
    private Long serialNumberAlt;

    @Column(name = "제재양정항목", length = 2)
    private String sanctionItem;

    @Column(name = "정지시작일", length = 8)
    private String colUnnamed;

    @Column(name = "정지종료일", length = 8)
    private String colUnnamed2;

    @Column(name = "영윤위제재양정항목", length = 2)
    private String sanctionItemAlt;

    @Column(name = "위반세부", length = 2)
    private String colUnnamed3;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "조항", length = 20)
    private String colUnnamed4;

    @Column(name = "위반기간시작일", length = 8)
    private String colUnnamed5;

    @Column(name = "위반기간종료일", length = 8)
    private String colUnnamed6;

    @Column(name = "세부사항", length = 200)
    private String Matter;

    @Column(name = "증권번호", length = 200)
    private String policyNumber;

    @Column(name = "상위MGR상이", length = 1)
    private String MGR;

    @Column(name = "경감여부", length = 1)
    private String Yn;

    @Column(name = "LMS통지", length = 1)
    private String lMS;

    @Column(name = "제재확정일", length = 8)
    private String sanction;

    @Column(name = "조치일자", length = 8)
    private String DateValue;

    @Column(name = "위원회개최일", length = 8)
    private String colUnnamed7;

    @Column(name = "제재시효만료일", length = 8)
    private String sanction2;

    @Column(name = "제재점수")
    private Long sanction3;

    @Column(name = "재심의여부", length = 1)
    private String ReviewYn;

    @Column(name = "귀속영윤위월", length = 6)
    private String colUnnamed8;

    @Column(name = "최종여부", length = 1)
    private String Yn2;

    @Column(name = "금융사고여부", length = 1)
    private String Yn3;

    @Column(name = "Mentor", length = 10)
    private String mentor;

    @Column(name = "MP", length = 10)
    private String mp;

    @Column(name = "EP", length = 10)
    private String ep;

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
        private String receptionDate;
        private String employeeCode;
        private Long serialNumber;
        private String category;
    }
}