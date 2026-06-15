package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.dto.EmployeeSurveyCreateRequest;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSurvey;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSurveyPage;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeSurveyService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

/**
 * 설계사 인성·열정 자가진단 설문 (관리자 인사조직 사원관리).
 *
 * <ul>
 *   <li>GET    /api/v1/hr/employee-surveys       — 목록 조회</li>
 *   <li>GET    /api/v1/hr/employee-surveys/{id}  — 상세 조회</li>
 *   <li>POST   /api/v1/hr/employee-surveys       — 등록</li>
 *   <li>DELETE /api/v1/hr/employee-surveys/{id}  — 삭제(소프트)</li>
 * </ul>
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/employee-surveys")
public class EmployeeSurveyController {

    private final EmployeeSurveyService employeeSurveyService;

    @GetMapping
    public ResponseEmployeeSurveyPage list(
            @RequestParam(required = false) String applicantName,
            @RequestParam(required = false) String writtenDateFrom,
            @RequestParam(required = false) String writtenDateTo,
            @PageableDefault(size = 20) Pageable pageable) {
        return employeeSurveyService.search(applicantName, writtenDateFrom, writtenDateTo, pageable);
    }

    @GetMapping("/{id}")
    public ResponseEmployeeSurvey detail(@PathVariable Long id) {
        return employeeSurveyService.detail(id);
    }

    @PostMapping
    public ResponseEmployeeSurvey create(@RequestBody EmployeeSurveyCreateRequest request) {
        return employeeSurveyService.create(request);
    }

    @DeleteMapping("/{id}")
    public ResponseEmployeeSurvey delete(@PathVariable Long id) {
        return employeeSurveyService.delete(id);
    }
}
