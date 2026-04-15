package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSJInsuranceManagementPage;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeSJInsuranceManagementService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/insurance-management")
@Slf4j
public class EmployeeSJInsuranceManagementController {

    private final EmployeeSJInsuranceManagementService employeeSJInsuranceManagementService;

    /**
     * 4대보험관리 목록 조회
     */
    @GetMapping
    public ResponseEmployeeSJInsuranceManagementPage getList(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return employeeSJInsuranceManagementService.findResponse(
                employeeCode, category, progressStatus, page, size);
    }
}
