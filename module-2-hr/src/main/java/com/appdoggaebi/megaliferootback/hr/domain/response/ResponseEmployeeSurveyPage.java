package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_EmployeeSurvey;
import lombok.Data;

import java.util.List;

/** 설계사 자가설문 목록 응답 래퍼 (페이지네이션). */
@Data
public class ResponseEmployeeSurveyPage {
    private String message;
    private boolean result;
    private List<Dto3_EmployeeSurvey> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
