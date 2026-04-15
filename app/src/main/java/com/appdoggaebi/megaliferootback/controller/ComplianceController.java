package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.*;
import com.appdoggaebi.megaliferootback.compliance.service.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance")
@Slf4j
public class ComplianceController {

    private final ComplaintService complaintService;
    private final EducationService educationService;
    private final MonitoringService monitoringService;
    private final SanctionService sanctionService;
    private final RmsService rmsService;

    // ── Complaint endpoints ──

    @GetMapping("/complaints")
    public ResponseComplaintPage getComplaints(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String complaintCategory,
            @RequestParam(required = false) String employeeCode) {
        return complaintService.searchComplaintsResponse(status, complaintCategory, employeeCode);
    }

    @GetMapping("/complaints/{id}")
    public ResponseComplaint getComplaint(@PathVariable Integer id) {
        return complaintService.findComplaintByIdResponse(id);
    }

    @PostMapping("/complaints")
    public ResponseComplaint registerComplaint(@RequestBody RiskComplaintManagement complaint) {
        return complaintService.registerComplaintResponse(complaint);
    }

    @PutMapping("/complaints/{id}/status")
    public ResponseComplaint updateComplaintStatus(
            @PathVariable Integer id,
            @RequestParam String status) {
        return complaintService.updateComplaintStatusResponse(id, status);
    }

    // ── Insurance Company Complaint endpoints ──

    @GetMapping("/complaints/insurance-company")
    public ResponseInsuranceCompanyComplaintPage getInsuranceCompanyComplaints(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String complaintCategory,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        return complaintService.searchInsuranceComplaintsResponse(employeeCode,
                insuranceCompanyCode, complaintCategory, startDate, endDate);
    }

    @PostMapping("/complaints/insurance-company")
    public ResponseInsuranceCompanyComplaint registerInsuranceComplaint(
            @RequestBody RiskInsuranceCompanyComplaint complaint) {
        return complaintService.registerInsuranceComplaintResponse(complaint);
    }

    // ── Imperfect Sales endpoints ──

    @GetMapping("/complaints/imperfect-sales")
    public ResponseImperfectSalesPage getImperfectSales(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        return complaintService.searchImperfectSalesResponse(employeeCode,
                insuranceCompanyCode, startDate, endDate);
    }

    @GetMapping("/complaints/imperfect-sales/stats")
    public ResponseImperfectSalesStatsPage getImperfectSalesStats(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch) {
        return complaintService.findImperfectSalesStatsResponse(accyymm, cdBranch);
    }

    // ── Education endpoints ──

    @GetMapping("/education/courses")
    public ResponseEducationCoursePage getCourses(
            @RequestParam(required = false) String educationType,
            @RequestParam(required = false) String educationCourseName) {
        return educationService.searchCoursesResponse(educationType, educationCourseName);
    }

    @GetMapping("/education/courses/{serialNumber}")
    public ResponseEducationCourse getCourse(@PathVariable Long serialNumber) {
        return educationService.findCourseByIdResponse(serialNumber);
    }

    @GetMapping("/education/completion")
    public ResponseEducationCompletionPage getCompletionStatus(
            @RequestParam(required = false) Long educationCourseSerialNumber,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String trainingCompletedYn) {
        return educationService.searchCompletionsResponse(educationCourseSerialNumber,
                employeeCode, trainingCompletedYn);
    }

    // ── Monitoring endpoints ──

    @GetMapping("/monitoring/high-amount-lapse")
    public ResponseRiskHighAmountLapsePage getHighAmountLapse(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findHighAmountLapseResponse(baseMonth, progressStatus, employeeCode);
    }

    @GetMapping("/monitoring/duplicate-contracts")
    public ResponseRiskDuplicateContractPage getDuplicateContracts(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findDuplicateContractsResponse(baseMonth, employeeCode);
    }

    @GetMapping("/monitoring/self-contracts")
    public ResponseRiskSelfContractPage getSelfContracts(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findSelfContractsResponse(baseMonth, employeeCode);
    }

    @GetMapping("/monitoring/inactive-agents")
    public ResponseRiskInactiveAgentPage getInactiveAgents(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findInactiveAgentsResponse(baseMonth, progressStatus, employeeCode);
    }

    @GetMapping("/monitoring/month-end-concentrated")
    public ResponseRiskMonthEndConcentratedPage getMonthEndConcentrated(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode) {
        return monitoringService.findMonthEndConcentratedResponse(performanceMonth, category, employeeCode);
    }

    // ── Sanction endpoints ──

    @GetMapping("/sanctions")
    public ResponseSanctionPage getSanctions(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String sanctionCategory,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        return sanctionService.searchSanctionsResponse(employeeCode, sanctionCategory, startDate, endDate);
    }

    @GetMapping("/sanctions/{serialNumber}")
    public ResponseSanction getSanction(@PathVariable Integer serialNumber) {
        return sanctionService.findSanctionByIdResponse(serialNumber);
    }

    @PostMapping("/sanctions")
    public ResponseSanction registerSanction(@RequestBody RiskGGSanctionRegistrationManagement sanction) {
        return sanctionService.registerSanctionResponse(sanction);
    }

    // ── RMS endpoints ──

    @GetMapping("/rms/results")
    public ResponseRmsResultPage getRmsResults(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch) {
        return rmsService.findRmsResultsResponse(accyymm, cdBranch);
    }

    @GetMapping("/rms/weights")
    public ResponseRmsResultPage getRmsWeights(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch) {
        return rmsService.findRmsWeightsResponse(accyymm, cdBranch);
    }
}
