package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_상세2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeDetail2.Id.class)
public class EmployeeDetail2 {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "입사신청일자", length = 8)
    private String RequestDate;

    @Column(name = "퇴사신청일자", length = 8)
    private String RequestDate2;

    @Column(name = "협회등록여부", length = 1)
    private String RegistrationYn;

    @Column(name = "생보협회등록일자", length = 8)
    private String registerDateAlt;

    @Column(name = "생보협회말소일자", length = 8)
    private String DateValue;

    @Column(name = "생보자격구분", length = 10)
    private String QualificationType;

    @Column(name = "생보협회보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "생보협회경력여부", length = 2)
    private String CareerYn;

    @Column(name = "손보협회등록일자", length = 8)
    private String nonLifeAssociationRegistrationDate;

    @Column(name = "손보협회말소일자", length = 8)
    private String DateValue2;

    @Column(name = "손보자격구분", length = 10)
    private String QualificationType2;

    @Column(name = "손보협회보험사", length = 10)
    private String InsuranceCompany2;

    @Column(name = "손보협회경력여부", length = 2)
    private String CareerYn2;

    @Column(name = "기타자격", length = 32)
    private String etcQualification;

    @Column(name = "기타자격취득일자", length = 8)
    private String etcQualificationAcquisitionDate;

    @Column(name = "FP이행보증가입일자", length = 8)
    private String fPGuaranteeDateValue;

    @Column(name = "FP이행보증만기일자", length = 8)
    private String fPGuaranteeMaturityDate;

    @Column(name = "위촉계약서접수일", length = 32)
    private String commission2Contract;

    @Column(name = "생보교육시작일자", length = 8)
    private String EducationStartDate;

    @Column(name = "생보교육종료일자", length = 8)
    private String EducationEndDate;

    @Column(name = "손보교육시작일자", length = 8)
    private String EducationStartDate2;

    @Column(name = "손보교육종료일자", length = 8)
    private String EducationEndDate2;

    @Column(name = "생보교육이수여부", length = 1)
    private String TrainingCompletedYn;

    @Column(name = "손보교육이수여부", length = 1)
    private String TrainingCompletedYn2;

    @Column(name = "등록자ID", length = 10)
    private String registrarID;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자ID", length = 10)
    private String modifierID;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String employeeCode;
    }
}