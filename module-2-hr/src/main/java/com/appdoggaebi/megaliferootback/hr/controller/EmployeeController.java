package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeePage;
import com.appdoggaebi.megaliferootback.hr.service.BranchEnrollmentService;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/employees")
@Slf4j
public class EmployeeController {

    private final EmployeeService employeeService;
    private final BranchEnrollmentService branchEnrollmentService;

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
            @RequestParam(required = false) String rankCode,
            @RequestParam(required = false) String positionCode,
            @RequestParam(required = false) String uniqueNumber,
            @RequestParam(required = false) String dateType,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String closedOrgInclude,
            @RequestParam(required = false) String directOnly,
            @PageableDefault(size = 20) Pageable pageable) {

        return employeeService.findAllResponse(
                storeCode, employeeName, employeeCode, employmentType,
                joinType, headquartersCode, businessUnitCode, branchCode, channel,
                rankCode, positionCode, uniqueNumber,
                dateType, dateFrom, dateTo, closedOrgInclude, directOnly, pageable);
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
     * - dateFrom/dateTo: 입사일자 범위 필터
     */
    @GetMapping("/status")
    public ResponseEmployeePage getEmployeeStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String resignedYn,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String dateType,
            @PageableDefault(size = 20) Pageable pageable) {

        return employeeService.findEmployeeStatusResponse(
                storeCode, headquartersCode, businessUnitCode, branchCode,
                employeeCode, employeeName,
                employmentType, resignedYn, dateFrom, dateTo, dateType, pageable);
    }

    /**
     * 지점별 재적 현황 조회
     * - 마감 스냅샷 기반 조직별 재적 사원수 (당월/전월/전전월 + 직급별 분류)
     */
    @GetMapping("/branch-enrollment")
    public GenericPageResponse getBranchEnrollment(
            @RequestParam String baseMonth,
            @RequestParam String storeCode) {
        List<Map<String, Object>> result = branchEnrollmentService.getBranchEnrollment(baseMonth, storeCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }
}
