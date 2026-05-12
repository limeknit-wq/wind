package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseCompletionJ;
import lombok.Data;

@Data
public class Dto1_EducationCompletion {

    private Long educationCourseSerialNumber;
    private Long serialNumber;
    private String employeeCode;
    private String trainingCompletedYn;
    private String completionFileName;
    private String completionFilePath;

    public Dto1_EducationCompletion(ComplianceEducationCourseCompletionJ entity) {
        this.educationCourseSerialNumber = entity.getEducationCourseSerialNumber();
        this.serialNumber = entity.getSerialNumber();
        this.employeeCode = entity.getEmployeeCode();
        this.trainingCompletedYn = entity.getTrainingCompletedYn();
        this.completionFileName = entity.getCompletionFileName();
        this.completionFilePath = entity.getCompletionFilePath();
    }
}
