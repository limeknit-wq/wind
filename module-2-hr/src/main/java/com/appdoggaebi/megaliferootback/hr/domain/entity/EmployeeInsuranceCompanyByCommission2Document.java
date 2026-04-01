package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_보험사별위촉서류")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeInsuranceCompanyByCommission2Document {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "코드분류", length = 20)
    private String codeClassification;

    @Column(name = "등록구분", length = 20)
    private String registrationCategory;

    @Column(name = "명칭", length = 100)
    private String name;

    @Column(name = "파일구분", length = 20)
    private String Category;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일경로", length = 500)
    private String filePath;

    @Column(name = "파일사이즈")
    private Integer colUnnamed;

    @Column(name = "파일종류", length = 100)
    private String Kind;

    @Column(name = "폴더", length = 100)
    private String colUnnamed2;

    @Column(name = "설명", length = 500)
    private String nameAlt;

    @Column(name = "등록사원코드", length = 30)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}