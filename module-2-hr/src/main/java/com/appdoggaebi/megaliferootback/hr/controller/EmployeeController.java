package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeePage;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/employees")
@Slf4j
public class EmployeeController {

    private final EmployeeService employeeService;

    /**
     * 사원 목록 조회 (필터 조건 적용)
     * - 조직(점포코드), 사원명, 사원코드, 재직구분, 입사구분, 본부, 사업단, 지사, 채널
     */
    @GetMapping
    public ResponseEmployeePage getEmployees(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String joinType,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String channel,
            @PageableDefault(size = 20) Pageable pageable) {

        return employeeService.findAllResponse(
                storeCode, employeeName, employeeCode, employmentType,
                joinType, headquartersCode, businessUnitCode, branchCode, channel, pageable);
    }

    /**
     * 사원 상세 조회 (사원코드)
     */
    @GetMapping("/{employeeCode}")
    public ResponseEmployee getEmployee(@PathVariable String employeeCode) {
        return employeeService.findByEmployeeCodeResponse(employeeCode);
    }

    /**
     * 사원현황 조회 (조직 계층별 + 재직구분)
     */
    @GetMapping("/status")
    public ResponseEmployeePage getEmployeeStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String resignedYn,
            @PageableDefault(size = 20) Pageable pageable) {

        return employeeService.findEmployeeStatusResponse(
                storeCode, headquartersCode, businessUnitCode, branchCode,
                employmentType, resignedYn, pageable);
    }
}
