package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원위촉서류")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeCommissionDocument {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드")
    private InsuranceCompanyCode insuranceCompanyCode;

    @Column(name = "등록구분", length = 20)
    private String registrationType;

    @Column(name = "명칭", length = 100)
    private String title;

    @Column(name = "파일구분", length = 20)
    private String fileType;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일사이즈")
    private Integer fileSize;

    @Column(name = "파일종류", length = 100)
    private String fileCategory;

    @Column(name = "폴더", length = 100)
    private String folder;

    @Column(name = "설명", length = 500)
    private String description;

    @Column(name = "등록자", length = 30)
    private String registrar;

    @Column(name = "등록일")
    private LocalDateTime registrationDate;
}
