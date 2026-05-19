package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagement;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseSeizureManagementPage;
import com.appdoggaebi.megaliferootback.accounting.service.HoldPersonService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/hold-persons")
@Slf4j
public class HoldPersonController {

    private final HoldPersonService holdPersonService;

    /**
     * 보류자 목록 조회 (필터 조건 적용)
     * - 기준년월, 사원코드, 압류상태, 압류구분
     */
    @GetMapping
    public ResponseSeizureManagementPage getHoldPersons(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String seizureStatus,
            @RequestParam(required = false, name = "holdType") String seizureType) {

        return holdPersonService.findAllResponse(
                storeCode, baseMonth, employeeCode, employeeName, seizureStatus, seizureType);
    }

    /**
     * 보류 설정 (압류상태를 '압류'로 변경)
     */
    @PostMapping("/{employeeCode}/hold")
    public ResponseSeizureManagement holdPerson(
            @PathVariable String employeeCode,
            @RequestParam String baseMonth,
            @RequestParam String caseNumber,
            @RequestParam Integer seizureSerialNumber) {

        return holdPersonService.holdPersonResponse(
                employeeCode, baseMonth, caseNumber, seizureSerialNumber);
    }

    /**
     * 보류 해제 (압류상태를 '해제'로 변경)
     */
    @PostMapping("/{employeeCode}/release")
    public ResponseSeizureManagement releasePerson(
            @PathVariable String employeeCode,
            @RequestParam String baseMonth,
            @RequestParam String caseNumber,
            @RequestParam Integer seizureSerialNumber) {

        return holdPersonService.releasePersonResponse(
                employeeCode, baseMonth, caseNumber, seizureSerialNumber);
    }
}
