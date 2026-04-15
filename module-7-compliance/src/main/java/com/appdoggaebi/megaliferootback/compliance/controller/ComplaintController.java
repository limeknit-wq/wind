package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesStatsPage;
import com.appdoggaebi.megaliferootback.compliance.service.ComplaintService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/complaints")
public class ComplaintController {

    private final ComplaintService complaintService;

    // --- Complaint Management (민원관리) ---

    @GetMapping
    public ResponseComplaintPage getComplaints(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String complaintCategory,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return complaintService.searchComplaintsResponse(status, complaintCategory, employeeCode, startDate, endDate, keyword, page, size);
    }

    @GetMapping("/{id}")
    public ResponseComplaint getComplaintDetail(@PathVariable Integer id) {
        return complaintService.findComplaintByIdResponse(id);
    }

    @PostMapping
    public ResponseComplaint registerComplaint(
            @RequestBody RiskComplaintManagement complaint) {
        return complaintService.registerComplaintResponse(complaint);
    }

    @PutMapping("/{id}/status")
    public ResponseComplaint updateComplaintStatus(
            @PathVariable Integer id,
            @RequestParam String status) {
        return complaintService.updateComplaintStatusResponse(id, status);
    }

    // --- Insurance Company Complaint (보험사 민원 VOC) ---

    @GetMapping("/insurance-company")
    public ResponseInsuranceCompanyComplaintPage getInsuranceComplaints(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String complaintCategory,
            @RequestParam(required = false) String processingCategory,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return complaintService.searchInsuranceComplaintsResponse(
                employeeCode, insuranceCompanyCode, complaintCategory, processingCategory, startDate, endDate, keyword, page, size);
    }

    @PostMapping("/insurance-company")
    public ResponseInsuranceCompanyComplaint registerInsuranceComplaint(
            @RequestBody RiskInsuranceCompanyComplaint complaint) {
        return complaintService.registerInsuranceComplaintResponse(complaint);
    }

    // --- Imperfect Sales (불완전판매) ---

    @GetMapping("/imperfect-sales")
    public ResponseImperfectSalesPage getImperfectSales(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String imperfectType,
            @RequestParam(required = false) String imperfectStatus,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return complaintService.searchImperfectSalesResponse(
                employeeCode, insuranceCompanyCode, imperfectType, imperfectStatus, startDate, endDate, keyword, page, size);
    }

    // --- Imperfect Sales Statistics (불완전판매 통계) ---

    @GetMapping("/imperfect-sales/stats")
    public ResponseImperfectSalesStatsPage getImperfectSalesStats(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return complaintService.findImperfectSalesStatsResponse(accyymm, cdBranch, page, size);
    }
}
