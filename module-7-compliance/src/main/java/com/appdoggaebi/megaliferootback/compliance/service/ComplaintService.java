package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSales;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSalesStats;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaint;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseInsuranceCompanyComplaintPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseImperfectSalesStatsPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskComplaintManagementRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskInsuranceCompanyComplaintRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskImperfectSalesRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.FsIMPERFECTSALESRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ComplaintService {

    private final RiskComplaintManagementRepository riskComplaintManagementRepository;
    private final RiskInsuranceCompanyComplaintRepository riskInsuranceCompanyComplaintRepository;
    private final RiskImperfectSalesRepository riskImperfectSalesRepository;
    private final FsIMPERFECTSALESRepository fsImperfectSalesRepository;

    // --- Complaint Management (민원관리) ---

    public List<RiskComplaintManagement> findAllComplaints() {
        return riskComplaintManagementRepository.findAll();
    }

    public Optional<RiskComplaintManagement> findComplaintById(Integer id) {
        return riskComplaintManagementRepository.findById(id);
    }

    public List<RiskComplaintManagement> searchComplaints(String status, String complaintCategory, String employeeCode) {
        if (status != null && complaintCategory != null) {
            return riskComplaintManagementRepository.findByProgressStatusAndComplaintCategory(status, complaintCategory);
        }
        if (status != null) {
            return riskComplaintManagementRepository.findByProgressStatus(status);
        }
        if (complaintCategory != null) {
            return riskComplaintManagementRepository.findByComplaintCategory(complaintCategory);
        }
        if (employeeCode != null) {
            return riskComplaintManagementRepository.findByRelatedEmployeeCode(employeeCode);
        }
        return riskComplaintManagementRepository.findAll();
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

    public ResponseComplaintPage searchComplaintsResponse(String status, String complaintCategory, String employeeCode, int page, int size) {
        ResponseComplaintPage response = new ResponseComplaintPage();
        try {
            List<RiskComplaintManagement> entities = searchComplaints(status, complaintCategory, employeeCode);
            List<DtoComplaint> dtoList = entities.stream()
                    .map(DtoComplaint::new)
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
                response.setContent(new DtoComplaint(entity.get()));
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
            response.setContent(new DtoComplaint(saved));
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
            response.setContent(new DtoComplaint(updated));
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Insurance Company Complaint (보험사 민원 VOC) ---

    public List<RiskInsuranceCompanyComplaint> findAllInsuranceComplaints() {
        return riskInsuranceCompanyComplaintRepository.findAll();
    }

    public List<RiskInsuranceCompanyComplaint> searchInsuranceComplaints(
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return riskInsuranceCompanyComplaintRepository.findByReceptionDateBetween(startDate, endDate);
        }
        if (insuranceCompanyCode != null) {
            return riskInsuranceCompanyComplaintRepository.findByInsuranceCompanyCode(insuranceCompanyCode);
        }
        if (complaintCategory != null) {
            return riskInsuranceCompanyComplaintRepository.findByComplaintCategory(complaintCategory);
        }
        return riskInsuranceCompanyComplaintRepository.findAll();
    }

    @Transactional
    public RiskInsuranceCompanyComplaint registerInsuranceComplaint(RiskInsuranceCompanyComplaint complaint) {
        return riskInsuranceCompanyComplaintRepository.save(complaint);
    }

    public ResponseInsuranceCompanyComplaintPage searchInsuranceComplaintsResponse(
            String employeeCode, String insuranceCompanyCode, String complaintCategory,
            String startDate, String endDate, int page, int size) {
        ResponseInsuranceCompanyComplaintPage response = new ResponseInsuranceCompanyComplaintPage();
        try {
            List<RiskInsuranceCompanyComplaint> entities = searchInsuranceComplaints(
                    employeeCode, insuranceCompanyCode, complaintCategory, startDate, endDate);
            List<DtoInsuranceCompanyComplaint> dtoList = entities.stream()
                    .map(DtoInsuranceCompanyComplaint::new)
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

    @Transactional
    public ResponseInsuranceCompanyComplaint registerInsuranceComplaintResponse(RiskInsuranceCompanyComplaint complaint) {
        ResponseInsuranceCompanyComplaint response = new ResponseInsuranceCompanyComplaint();
        try {
            RiskInsuranceCompanyComplaint saved = registerInsuranceComplaint(complaint);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(new DtoInsuranceCompanyComplaint(saved));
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

    public List<RiskImperfectSales> searchImperfectSales(String employeeCode, String insuranceCompanyCode,
                                                          String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return riskImperfectSalesRepository.findByProcessDateBetween(startDate, endDate);
        }
        if (employeeCode != null) {
            return riskImperfectSalesRepository.findByRelatedEmployeeCode(employeeCode);
        }
        if (insuranceCompanyCode != null) {
            return riskImperfectSalesRepository.findByInsuranceCompanyCode(insuranceCompanyCode);
        }
        return riskImperfectSalesRepository.findAll();
    }

    public ResponseImperfectSalesPage searchImperfectSalesResponse(String employeeCode, String insuranceCompanyCode,
                                                                     String startDate, String endDate, int page, int size) {
        ResponseImperfectSalesPage response = new ResponseImperfectSalesPage();
        try {
            List<RiskImperfectSales> entities = searchImperfectSales(employeeCode, insuranceCompanyCode, startDate, endDate);
            List<DtoImperfectSales> dtoList = entities.stream()
                    .map(DtoImperfectSales::new)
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
            List<DtoImperfectSalesStats> dtoList = entities.stream()
                    .map(DtoImperfectSalesStats::new)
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
