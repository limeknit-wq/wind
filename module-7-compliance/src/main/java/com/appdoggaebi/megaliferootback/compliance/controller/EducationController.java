package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCoursePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCompletionPage;
import com.appdoggaebi.megaliferootback.compliance.service.EducationService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/education")
public class EducationController {

    private final EducationService educationService;

    /** 교육일정 리스트 (상단 그리드) — 리스크_교육과정이수현황_마스터 */
    @GetMapping("/courses")
    public ResponseEducationCoursePage getCourses(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String educationCourseName,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return educationService.searchCoursesResponse(startDate, endDate, educationCourseName, page, size);
    }

    @GetMapping("/courses/{masterSerialNumber}")
    public ResponseEducationCourse getCourseDetail(
            @PathVariable Integer masterSerialNumber) {
        return educationService.findCourseByIdResponse(masterSerialNumber);
    }

    /** 사업단/지점 정보 (하단 그리드) — 리스크_교육과정이수현황_상세 */
    @GetMapping("/completion")
    public ResponseEducationCompletionPage getCompletionStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) Integer educationCourseSerialNumber,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        return educationService.searchCompletionsResponse(storeCode, educationCourseSerialNumber, startDate, endDate, page, size);
    }
}
