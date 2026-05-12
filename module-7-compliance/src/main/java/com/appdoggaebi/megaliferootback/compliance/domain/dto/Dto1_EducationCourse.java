package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseManagement;
import lombok.Data;

@Data
public class Dto1_EducationCourse {

    private Long serialNumber;
    private String educationCourseName;
    private String educationType;
    private String education;
    private String education2;
    private String education3;
    private String colUnnamed;
    private String colUnnamed2;
    private String education4;
    private String education5;
    private String remarks;

    public Dto1_EducationCourse(ComplianceEducationCourseManagement entity) {
        this.serialNumber = entity.getSerialNumber();
        this.educationCourseName = entity.getEducationCourseName();
        this.educationType = entity.getEducationType();
        this.education = entity.getEducation();
        this.education2 = entity.getEducation2();
        this.education3 = entity.getEducation3();
        this.colUnnamed = entity.getColUnnamed();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.education4 = entity.getEducation4();
        this.education5 = entity.getEducation5();
        this.remarks = entity.getRemarks();
    }
}
