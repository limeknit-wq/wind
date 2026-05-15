package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import lombok.Data;

import java.time.format.DateTimeFormatter;

@Data
public class Dto1_EducationCourse {

    private Integer masterSerialNumber;
    private String educationCourseName;
    private String educationType;
    private String education;
    private String educationStartDate;
    private String educationEndDate;
    private String educationRegistrationDate;
    private String educationHours;
    private String educationMaterial;       // 교육자료 (파일명)
    private String educationInstructor;
    private String remarks;
    private String registerEmployeeCode;
    private String registerDate;
    private String modifyEmployeeCode;
    private String modifyDate;
    private String completionStatus;

    public Dto1_EducationCourse(RiskEducationCourseCompletionStatus2Master entity) {
        this.masterSerialNumber = entity.getMasterSerialNumber();
        this.educationCourseName = entity.getEducationCourseName();
        this.educationType = entity.getEducationType();
        this.education = entity.getEducation();
        this.educationStartDate = entity.getEducation2();
        this.educationEndDate = entity.getEducation3();
        // 교육등록일 = 교육시작일 (MegaNet 동일)
        this.educationRegistrationDate = entity.getEducation2();
        this.educationHours = entity.getEducation4();
        this.educationMaterial = entity.getFileName();
        this.educationInstructor = entity.getEducation5();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        if (entity.getRegisterDate() != null) {
            this.registerDate = entity.getRegisterDate().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        }
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        if (entity.getModifyDate() != null) {
            this.modifyDate = entity.getModifyDate().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        }
        // DB에 저장된 완료현황 (MegaNet SP 계산값)
        this.completionStatus = entity.getCompletionStatus();
    }
}
