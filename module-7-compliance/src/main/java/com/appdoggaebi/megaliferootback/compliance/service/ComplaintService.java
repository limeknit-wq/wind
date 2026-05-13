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
import com.appdoggaebi.megaliferootback.compliance.repository.RiskComplaintManagementRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskInsuranceCompanyComplaintRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskInsuranceCompanyVOCComplaintRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskImperfectSalesRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.FsIMPERFECTSALESRepository;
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
    private final RiskComplaintManagementRepository riskComplaintManagementRepository;
    private final RiskInsuranceCompanyComplaintRepository riskInsuranceCompanyComplaintRepository;
    private final RiskInsuranceCompanyVOCComplaintRepository riskVOCComplaintRepository;
    private final RiskImperfectSalesRepository riskImperfectSalesRepository;
    private final FsIMPERFECTSALESRepository fsImperfectSalesRepository;

    private static String normalizeDate(String date) {
        return date == null ? null : date.replace("-", "");
    }

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    private Set<String> resolveStoreCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.findDescendantStoreCodes(storeCode);
    }

    // --- Complaint Management (민원관리) ---

    public List<RiskComplaintManagement> findAllComplaints() {
        return riskComplaintManagementRepository.findAll();
    }

    public Optional<RiskComplaintManagement> findComplaintById(Integer id) {
        return riskComplaintManagementRepository.findById(id);
    }

    public List<RiskComplaintManagement> searchComplaints(String storeCode, String status, String complaintCategory,
            String employeeCode, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);
        Set<String> empCodes = resolveEmpCodes(storeCode);

        return riskComplaintManagementRepository.findAll().stream()
                .filter(e -> {
                    // storeCode org filter: match relatedEmployeeCode or employeeCode
                    if (empCodes == null) return true;
                    return empCodes.contains(e.getRelatedEmployeeCode())
                            || empCodes.contains(e.getEmployeeCode());
                })
                .filter(e -> {
                    // MegaNet SP(risk:FPComplainManagementPgm_s)는 진행상태=99(전체)여도
                    // S04(종결) 건을 기본 제외함 → status 미지정 시 S04 제외
                    if (status == null || status.isEmpty()) {
                        return !"S04".equals(e.getProgressStatus());
                    }
                    return status.equals(e.getProgressStatus());
                })
                .filter(e -> complaintCategory == null || complaintCategory.isEmpty() || complaintCategory.equals(e.getComplaintCategory()))
                .filter(e -> employeeCode == null || employeeCode.isEmpty() || employeeCode.equals(e.getRelatedEmployeeCode())
                        || employeeCode.equals(e.getEmployeeCode()))
                .filter(e -> normStart == null || normStart.isEmpty() || e.getReceptionDate() == null
                        || e.getReceptionDate().compareTo(normStart) >= 0)
                .filter(e -> normEnd == null || normEnd.isEmpty() || e.getReceptionDate() == null
                        || e.getReceptionDate().compareTo(normEnd) <= 0)
                .filter(e -> {
                    if (keyword == null || keyword.isEmpty()) return true;
                    String kw = keyword.toLowerCase();
                    return (e.getComplaint() != null && e.getComplaint().toLowerCase().contains(kw))
                            || (e.getContent() != null && e.getContent().toLowerCase().contains(kw))
                            || (e.getReceptionName() != null && e.getReceptionName().toLowerCase().contains(kw))
                            || (e.getRelatedEmployeeCode() != null && e.getRelatedEmployeeCode().toLowerCase().contains(kw));
                })
                .collect(Collectors.toList());
    }

    @Transactional
    public RiskComplaintManagement registerComplaint(RiskComplaintManagement complaint) {
        return riskComplaintManagementRepository.save(complaint);
    }

    @Transactional
    public RiskComplaintManagement updateComplaintStatus(Integer id, String status) {
        RiskComplaintManagement complaint = riskComplaintManagementRepository.findById(id)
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
        return riskComplaintManagementRepository.save(updated);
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
    // 올바른 테이블: 리스크_보험사VOC민원 (RiskInsuranceCompanyVOCComplaint)
    // 기존 리스크_보험사민원은 구형 테이블 (수금_사원코드+일련번호 PK, 옛 포맷 사원코드)
    // 블루프린트 Risk__VOCHistoryPgm_NEW.md 의 ds_list 컬럼과 리스크_보험사VOC민원 테이블이 일치

    public List<RiskInsuranceCompanyVOCComplaint> searchVOCComplaints(String storeCode,
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String processingCategory, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);
        // VOC 테이블은 관련사원코드 필드가 M4xxxxx 형식 → empCodes로 조직필터
        Set<String> empCodes = resolveEmpCodes(storeCode);

        return riskVOCComplaintRepository.findAll().stream()
                .filter(e -> {
                    if (empCodes == null) return true;
                    return empCodes.contains(e.getRelatedEmployeeCode());
                })
                .filter(e -> employeeCode == null || employeeCode.isEmpty()
                        || employeeCode.equals(e.getRelatedEmployeeCode()))
                .filter(e -> insuranceCompanyCode == null || insuranceCompanyCode.isEmpty()
                        || insuranceCompanyCode.equals(e.getInsuranceCompanyCode()))
                .filter(e -> complaintCategory == null || complaintCategory.isEmpty()
                        || complaintCategory.equals(e.getComplaintCategory()))
                .filter(e -> processingCategory == null || processingCategory.isEmpty()
                        || processingCategory.equals(e.getProcessingResult()))
                .filter(e -> {
                    // 접수일 필드: colUnnamed (YYYYMMDD)
                    String recDate = e.getColUnnamed();
                    if (normStart != null && !normStart.isEmpty()) {
                        if (recDate == null || recDate.compareTo(normStart) < 0) return false;
                    }
                    if (normEnd != null && !normEnd.isEmpty()) {
                        if (recDate == null || recDate.compareTo(normEnd) > 0) return false;
                    }
                    return true;
                })
                .filter(e -> {
                    if (keyword == null || keyword.isEmpty()) return true;
                    String kw = keyword.toLowerCase();
                    return (e.getComplaint() != null && e.getComplaint().toLowerCase().contains(kw))
                            || (e.getRelatedEmployeeCode() != null && e.getRelatedEmployeeCode().toLowerCase().contains(kw))
                            || (e.getContent() != null && e.getContent().toLowerCase().contains(kw));
                })
                .collect(Collectors.toList());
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
        return riskInsuranceCompanyComplaintRepository.save(complaint);
    }

    public ResponseInsuranceCompanyComplaintPage searchInsuranceComplaintsResponse(String storeCode,
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String processingCategory, String startDate, String endDate, String keyword,
            boolean unmatchedOnly, int page, int size) {
        ResponseInsuranceCompanyComplaintPage response = new ResponseInsuranceCompanyComplaintPage();
        try {
            List<RiskInsuranceCompanyVOCComplaint> entities;
            if (unmatchedOnly) {
                // 비매칭 탭: org 필터 없이 매칭여부='N'인 레코드만 (비매칭은 관련사원 미지정)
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

    public List<RiskImperfectSales> findAllImperfectSales() {
        return riskImperfectSalesRepository.findAll();
    }

    public List<RiskImperfectSales> searchImperfectSales(String storeCode, String employeeCode, String insuranceCompanyCode,
            String imperfectType, String imperfectStatus, String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);
        Set<String> empCodes = resolveEmpCodes(storeCode);

        return riskImperfectSalesRepository.findAll().stream()
                .filter(e -> {
                    // storeCode org filter: match relatedEmployeeCode
                    if (empCodes == null) return true;
                    return empCodes.contains(e.getRelatedEmployeeCode());
                })
                .filter(e -> employeeCode == null || employeeCode.isEmpty()
                        || employeeCode.equals(e.getRelatedEmployeeCode()))
                .filter(e -> insuranceCompanyCode == null || insuranceCompanyCode.isEmpty()
                        || insuranceCompanyCode.equals(e.getInsuranceCompanyCode()))
                .filter(e -> imperfectType == null || imperfectType.isEmpty()
                        || imperfectType.equals(e.getCode()))
                .filter(e -> imperfectStatus == null || imperfectStatus.isEmpty()
                        || imperfectStatus.equals(e.getRemarks()))
                .filter(e -> normStart == null || normStart.isEmpty() || e.getProcessDate() == null
                        || e.getProcessDate().compareTo(normStart) >= 0)
                .filter(e -> normEnd == null || normEnd.isEmpty() || e.getProcessDate() == null
                        || e.getProcessDate().compareTo(normEnd) <= 0)
                .filter(e -> {
                    if (keyword == null || keyword.isEmpty()) return true;
                    String kw = keyword.toLowerCase();
                    return (e.getRelatedEmployeeCode() != null && e.getRelatedEmployeeCode().toLowerCase().contains(kw))
                            || (e.getPolicyNumber() != null && e.getPolicyNumber().toLowerCase().contains(kw));
                })
                .collect(Collectors.toList());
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
            return fsImperfectSalesRepository.findByAccyymmAndCdBranch(accyymm, cdBranch);
        }
        if (accyymm != null) {
            return fsImperfectSalesRepository.findByAccyymm(accyymm);
        }
        if (cdBranch != null) {
            return fsImperfectSalesRepository.findByCdBranch(cdBranch);
        }
        return fsImperfectSalesRepository.findAll();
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
