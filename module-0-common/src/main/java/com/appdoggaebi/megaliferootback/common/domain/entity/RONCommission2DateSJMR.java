package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "라이나_위촉일자수정목록")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RONCommission2DateSJMR.Id.class)
public class RONCommission2DateSJMR {

    @jakarta.persistence.Id
    @Column(name = "사번", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 255)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "재직", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 255)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "위촉일자")
    private LocalDateTime commissionDate;

    @jakarta.persistence.Id
    @Column(name = "해촉일자")
    private LocalDateTime dismissalDate;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 255)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 255)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "센터", length = 255)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 255)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "신구구분", length = 255)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "라이나생명_실제위촉일자", length = 255)
    private String Name_CommissionDate;

    @jakarta.persistence.Id
    @Column(name = "생년월일", length = 255)
    private String birthDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String Name;
        private String colUnnamed2;
        private String insuranceCompany;
        private String agentCode;
        private LocalDateTime commissionDate;
        private LocalDateTime dismissalDate;
        private String businessUnitCode;
        private String headquartersCode;
        private String subBranchCode;
        private String colUnnamed3;
        private String teamCode;
        private String Category;
        private String Name_CommissionDate;
        private String birthDate;
    }
}