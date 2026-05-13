package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import lombok.Data;

@Data
public class Dto1_EducationCompletion {

    private Integer detailSerialNumber;
    private Integer masterSerialNumber;
    private String educationCourseName;
    private String storeCode;
    private String buName;
    private String hqName;
    private String branchName;
    private String progressStatus;
    private String employeeCode;
    private Long headcount;
    private Long educationCompletionCount;
    private String educationCompletionRate;
    private String fileName;
    private String remarks;

    public Dto1_EducationCompletion(RiskEducationCourseCompletionStatus2Detail entity) {
        this.detailSerialNumber = entity.getDetailSerialNumber();
        this.masterSerialNumber = entity.getMasterSerialNumber();
        this.storeCode = entity.getStoreCode();
        this.educationCompletionCount = entity.getEducation();
        this.fileName = entity.getFileName();
        this.remarks = entity.getRemarks();
    }

    public Dto1_EducationCompletion(RiskEducationCourseCompletionStatus2Detail entity,
                                     String educationCourseName, String buName, String hqName, String branchName) {
        this(entity);
        this.educationCourseName = educationCourseName;
        this.buName = buName;
        this.hqName = hqName;
        this.branchName = branchName;
    }
}
