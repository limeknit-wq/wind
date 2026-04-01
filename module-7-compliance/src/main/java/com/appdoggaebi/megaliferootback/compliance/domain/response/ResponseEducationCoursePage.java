package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCourse;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEducationCoursePage {

    private String message;
    private boolean result;
    private List<DtoEducationCourse> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
