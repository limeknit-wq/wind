package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "동양생명_검증자료_백성흠")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DongyangLifeGJDataBSH.Id.class)
public class DongyangLifeGJDataBSH {

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "설계사코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "설계사명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "보험종류", length = 200)
    private String insuranceKind;

    @jakarta.persistence.Id
    @Column(name = "계약부활일자", length = 10)
    private String contractDateValue;

    @jakarta.persistence.Id
    @Column(name = "계약자성명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "반송일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 100)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "계약구분코드", length = 100)
    private String contractTypeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String policyNumber;
        private String Code;
        private String Name;
        private String insuranceKind;
        private String contractDateValue;
        private String contractorName;
        private String DateValue;
        private String contractType;
        private String contractTypeCode;
    }
}