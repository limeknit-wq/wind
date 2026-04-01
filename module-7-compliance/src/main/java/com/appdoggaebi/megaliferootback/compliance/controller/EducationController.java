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

    @GetMapping("/courses")
    public ResponseEducationCoursePage getCourses(
            @RequestParam(required = false) String educationType,
            @RequestParam(required = false) String educationCourseName) {
        return educationService.searchCoursesResponse(educationType, educationCourseName);
    }

    @GetMapping("/courses/{serialNumber}")
    public ResponseEducationCourse getCourseDetail(
            @PathVariable Long serialNumber) {
        return educationService.findCourseByIdResponse(serialNumber);
    }

    @GetMapping("/completion")
    public ResponseEducationCompletionPage getCompletionStatus(
            @RequestParam(required = false) Long educationCourseSerialNumber,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String trainingCompletedYn) {
        return educationService.searchCompletionsResponse(
                educationCourseSerialNumber, employeeCode, trainingCompletedYn);
    }
}
