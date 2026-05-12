package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCourse;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEducationCoursePage {

    private String message;
    private boolean result;
    private List<Dto1_EducationCourse> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
