package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_EmployeeSurvey;
import lombok.Data;

/** 설계사 자가설문 단건 응답 래퍼 (상세/등록/삭제 공용). */
@Data
public class ResponseEmployeeSurvey {
    private String message;
    private boolean result;
    private Dto3_EmployeeSurvey content;

    public static ResponseEmployeeSurvey ok(String message, Dto3_EmployeeSurvey content) {
        ResponseEmployeeSurvey r = new ResponseEmployeeSurvey();
        r.setResult(true);
        r.setMessage(message);
        r.setContent(content);
        return r;
    }

    public static ResponseEmployeeSurvey fail(String message) {
        ResponseEmployeeSurvey r = new ResponseEmployeeSurvey();
        r.setResult(false);
        r.setMessage(message);
        r.setContent(null);
        return r;
    }
}
