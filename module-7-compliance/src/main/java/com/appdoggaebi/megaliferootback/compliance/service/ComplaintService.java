package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyVOCComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_Complaint;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto2_InsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto3_ImperfectSales;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto3_ImperfectSalesStats;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesStatsPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskComplaintManagementQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskInsuranceCompanyComplaintQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskInsuranceCompanyVOCComplaintQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskImperfectSalesQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.FsIMPERFECTSALESQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ComplaintService {

    private final OrgFilterService orgFilterService;
    private final RiskComplaintManagementQdslRepository riskComplaintManagementQdslRepository;
    private final RiskInsuranceCompanyComplaintQdslRepository riskInsuranceCompanyComplaintQdslRepository;
    private final RiskInsuranceCompanyVOCComplaintQdslRepository riskVOCComplaintQdslRepository;
    private final RiskImperfectSalesQdslRepository riskImperfectSalesQdslRepository;
    private final FsIMPERFECTSALESQdslRepository fsImperfectSalesQdslRepository;

    private static String normalizeDate(String date) {
        return date == null ? null : date.replace("-", "");
    }

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    // --- Complaint Management (민원관리) ---

    public List<RiskComplaintManagement> findAllComplaints() {
        return riskComplaintManagementQdslRepository.findAll();
    }

    public Optional<RiskComplaintManagement> findComplaintById(Integer id) {
        return riskComplaintManagementQdslRepository.findById(id);
    }

    public List<RiskComplaintManagement> searchComplaints(String storeCode, String status, String complaintCategory,
            String employeeCode, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);

        List<RiskComplaintManagement> list = riskComplaintManagementQdslRepository.search(
                status, complaintCategory, employeeCode, normStart, normEnd, keyword);

        // empCodes org filter in-memory (MSSQL 2100 param limit)
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null) {
            list = list.stream()
                    .filter(e -> empCodes.contains(e.getRelatedEmployeeCode())
                            || empCodes.contains(e.getEmployeeCode()))
                    .collect(Collectors.toList());
        }
        return list;
    }

    @Transactional
    public RiskComplaintManagement registerComplaint(RiskComplaintManagement complaint) {
        return riskComplaintManagementQdslRepository.save(complaint);
    }

    @Transactional
    public RiskComplaintManagement updateComplaintStatus(Integer id, String status) {
        RiskComplaintManagement complaint = riskComplaintManagementQdslRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Complaint not found with id: " + id));
        RiskComplaintManagement updated = RiskComplaintManagement.builder()
                .number(complaint.getNumber())
                .receptionDate(complaint.getReceptionDate())
                .progressStatus(status)
                .submissionDate(complaint.getSubmissionDate())
                .complaintCategory(complaint.getComplaintCategory())
                .complaintTypeMajor(complaint.getComplaintTypeMajor())
                .complaintTypeMinor(complaint.getComplaintTypeMinor())
                .complaint(complaint.getComplaint())
                .content(complaint.getContent())
                .relatedEmployeeCode(complaint.getRelatedEmployeeCode())
                .policyNumber(complaint.getPolicyNumber())
                .employeeCode(complaint.getEmployeeCode())
                .receptionName(complaint.getReceptionName())
                .receptionPath(complaint.getReceptionPath())
                .processingResult(complaint.getProcessingResult())
                .closingDate(complaint.getClosingDate())
                .remarks(complaint.getRemarks())
                .registerEmployeeCode(complaint.getRegisterEmployeeCode())
                .registerDate(complaint.getRegisterDate())
                .modifyEmployeeCode(complaint.getModifyEmployeeCode())
                .modifyDate(complaint.getModifyDate())
                .complaintTypeDetail(complaint.getComplaintTypeDetail())
                .receptionManager(complaint.getReceptionManager())
                .documentAttachmentFile(complaint.getDocumentAttachmentFile())
                .processingContent(complaint.getProcessingContent())
                .processingRequestAttachmentFile(complaint.getProcessingRequestAttachmentFile())
                .answerAttachmentFile(complaint.getAnswerAttachmentFile())
                .answerRegisterDate(complaint.getAnswerRegisterDate())
                .documentAttachmentFilePath(complaint.getDocumentAttachmentFilePath())
                .processingAttachmentFilePath(complaint.getProcessingAttachmentFilePath())
                .answerAttachmentFilePath(complaint.getAnswerAttachmentFilePath())
                .build();
        return riskComplaintManagementQdslRepository.save(updated);
    }

    public ResponseComplaintPage searchComplaintsResponse(String storeCode, String status, String complaintCategory,
            String employeeCode, String startDate, String endDate, String keyword, int page, int size) {
        ResponseComplaintPage response = new ResponseComplaintPage();
        try {
            List<RiskComplaintManagement> entities = searchComplaints(storeCode, status, complaintCategory, employeeCode, startDate, endDate, keyword);
            List<Dto2_Complaint> dtoList = entities.stream()
                    .map(Dto2_Complaint::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    public ResponseComplaint findComplaintByIdResponse(Integer id) {
        ResponseComplaint response = new ResponseComplaint();
        try {
            Optional<RiskComplaintManagement> entity = findComplaintById(id);
            if (entity.isPresent()) {
                response.setMessage("success");
                response.setResult(true);
                response.setContent(new Dto2_Complaint(entity.get()));
            } else {
                response.setMessage("not found");
                response.setResult(false);
            }
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    @Transactional
    public ResponseComplaint registerComplaintResponse(RiskComplaintManagement complaint) {
        ResponseComplaint response = new ResponseComplaint();
        try {
            RiskComplaintManagement saved = registerComplaint(complaint);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(new Dto2_Complaint(saved));
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    @Transactional
    public ResponseComplaint updateComplaintStatusResponse(Integer id, String status) {
        ResponseComplaint response = new ResponseComplaint();
        try {
            RiskComplaintManagement updated = updateComplaintStatus(id, status);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(new Dto2_Complaint(updated));
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Insurance Company Complaint (보험사 민원 VOC) ---

    public List<RiskInsuranceCompanyVOCComplaint> searchVOCComplaints(String storeCode,
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String processingCategory, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);

        List<RiskInsuranceCompanyVOCComplaint> list = riskVOCComplaintQdslRepository.search(
                employeeCode, insuranceCompanyCode, complaintCategory,
                processingCategory, normStart, normEnd, keyword);

        // empCodes org filter in-memory
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null) {
            list = list.stream()
                    .filter(e -> empCodes.contains(e.getRelatedEmployeeCode()))
                    .collect(Collectors.toList());
        }
        return list;
    }

    private Map<String, Object> vocToMap(RiskInsuranceCompanyVOCComplaint e) {
        Map<String, Object> m = new HashMap<>();
        m.put("number", e.getNumber());
        m.put("receptionDate", e.getColUnnamed());
        m.put("complaintCategory", e.getComplaintCategory());
        m.put("complaintType_Classification", e.getComplaintType_Classification());
        m.put("complaintType_Classification2", e.getComplaintType_Classification2());
        m.put("complaintType_Detail", e.getComplaintType_Detail());
        m.put("complainant", e.getComplaint());
        m.put("requestContent", e.getContent());
        m.put("relatedEmployeeCode", e.getRelatedEmployeeCode());
        m.put("processingResult", e.getProcessingResult());
        m.put("closingDate", e.getDateValue());
        m.put("insuranceCompanyCode", e.getInsuranceCompanyCode());
        m.put("policyNumber", e.getPolicyNumber());
        m.put("matchingYn", e.getYn());
        m.put("unmatchedReason", e.getColUnnamed2());
        return m;
    }

    @Transactional
    public RiskInsuranceCompanyComplaint registerInsuranceComplaint(RiskInsuranceCompanyComplaint complaint) {
        return riskInsuranceCompanyComplaintQdslRepository.save(complaint);
    }

    public ResponseInsuranceCompanyComplaintPage searchInsuranceComplaintsResponse(String storeCode,
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String processingCategory, String startDate, String endDate, String keyword,
            boolean unmatchedOnly, int page, int size) {
        ResponseInsuranceCompanyComplaintPage response = new ResponseInsuranceCompanyComplaintPage();
        try {
            List<RiskInsuranceCompanyVOCComplaint> entities;
            if (unmatchedOnly) {
                entities = searchVOCComplaints(null, employeeCode, insuranceCompanyCode,
                        complaintCategory, processingCategory, startDate, endDate, keyword)
                        .stream()
                        .filter(e -> "N".equals(e.getYn()))
                        .collect(Collectors.toList());
            } else {
                entities = searchVOCComplaints(storeCode, employeeCode, insuranceCompanyCode,
                        complaintCategory, processingCategory, startDate, endDate, keyword);
            }
            List<Map<String, Object>> mapList = entities.stream()
                    .map(this::vocToMap)
                    .collect(Collectors.toList());
            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(mapList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    @Transactional
    public ResponseInsuranceCompanyComplaint registerInsuranceComplaintResponse(RiskInsuranceCompanyComplaint complaint) {
        ResponseInsuranceCompanyComplaint response = new ResponseInsuranceCompanyComplaint();
        try {
            RiskInsuranceCompanyComplaint saved = registerInsuranceComplaint(complaint);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(new Dto2_InsuranceCompanyComplaint(saved));
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Imperfect Sales (불완전판매) ---

    public List<RiskImperfectSales> searchImperfectSales(String storeCode, String employeeCode, String insuranceCompanyCode,
            String imperfectType, String imperfectStatus, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);

        List<RiskImperfectSales> list = riskImperfectSalesQdslRepository.search(
                employeeCode, insuranceCompanyCode, imperfectType, imperfectStatus,
                normStart, normEnd, keyword);

        // empCodes org filter in-memory
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null) {
            list = list.stream()
                    .filter(e -> empCodes.contains(e.getRelatedEmployeeCode()))
                    .collect(Collectors.toList());
        }
        return list;
    }

    public ResponseImperfectSalesPage searchImperfectSalesResponse(String storeCode, String employeeCode, String insuranceCompanyCode,
            String imperfectType, String imperfectStatus, String startDate, String endDate, String keyword, int page, int size) {
        ResponseImperfectSalesPage response = new ResponseImperfectSalesPage();
        try {
            List<RiskImperfectSales> entities = searchImperfectSales(storeCode, employeeCode, insuranceCompanyCode,
                    imperfectType, imperfectStatus, startDate, endDate, keyword);
            List<Dto3_ImperfectSales> dtoList = entities.stream()
                    .map(Dto3_ImperfectSales::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Imperfect Sales Statistics (불완전판매 통계 - FS) ---

    public List<FsIMPERFECTSALES> findImperfectSalesStats(String accyymm, String cdBranch) {
        if (accyymm != null && cdBranch != null) {
            return fsImperfectSalesQdslRepository.findByAccyymmAndCdBranch(accyymm, cdBranch);
        }
        if (accyymm != null) {
            return fsImperfectSalesQdslRepository.findByAccyymm(accyymm);
        }
        if (cdBranch != null) {
            return fsImperfectSalesQdslRepository.findByCdBranch(cdBranch);
        }
        return fsImperfectSalesQdslRepository.findAll();
    }

    public ResponseImperfectSalesStatsPage findImperfectSalesStatsResponse(String accyymm, String cdBranch, int page, int size) {
        ResponseImperfectSalesStatsPage response = new ResponseImperfectSalesStatsPage();
        try {
            List<FsIMPERFECTSALES> entities = findImperfectSalesStats(accyymm, cdBranch);
            List<Dto3_ImperfectSalesStats> dtoList = entities.stream()
                    .map(Dto3_ImperfectSalesStats::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }
}
