package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsSYNTHESIZEANALYSISV2;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto13_RmsResult;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRmsResultPage;
import com.appdoggaebi.megaliferootback.compliance.repository.FsSYNTHESIZEANALYSISV2Repository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RmsService {

    private final FsSYNTHESIZEANALYSISV2Repository synthesizeAnalysisRepository;

    // --- RMS Results (RMS 결과) ---

    public List<FsSYNTHESIZEANALYSISV2> findRmsResults(String accyymm, String cdBranch) {
        if (accyymm != null && cdBranch != null) {
            return synthesizeAnalysisRepository.findByAccyymmAndCdBranch(accyymm, cdBranch);
        }
        if (accyymm != null) {
            return synthesizeAnalysisRepository.findByAccyymm(accyymm);
        }
        if (cdBranch != null) {
            return synthesizeAnalysisRepository.findByCdBranch(cdBranch);
        }
        return synthesizeAnalysisRepository.findAll();
    }

    public ResponseRmsResultPage findRmsResultsResponse(String accyymm, String cdBranch, int page, int size) {
        ResponseRmsResultPage response = new ResponseRmsResultPage();
        try {
            List<FsSYNTHESIZEANALYSISV2> entities = findRmsResults(accyymm, cdBranch);
            List<Dto13_RmsResult> dtoList = entities.stream()
                    .map(Dto13_RmsResult::new)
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

    // --- RMS Weights (RMS 가중치) ---

    public List<FsSYNTHESIZEANALYSISV2> findRmsWeights(String accyymm, String cdBranch) {
        if (accyymm != null && cdBranch != null) {
            return synthesizeAnalysisRepository.findByAccyymmAndCdBranch(accyymm, cdBranch);
        }
        if (accyymm != null) {
            return synthesizeAnalysisRepository.findByAccyymm(accyymm);
        }
        if (cdBranch != null) {
            return synthesizeAnalysisRepository.findByCdBranch(cdBranch);
        }
        return synthesizeAnalysisRepository.findAll();
    }

    public ResponseRmsResultPage findRmsWeightsResponse(String accyymm, String cdBranch, int page, int size) {
        ResponseRmsResultPage response = new ResponseRmsResultPage();
        try {
            List<FsSYNTHESIZEANALYSISV2> entities = findRmsWeights(accyymm, cdBranch);
            List<Dto13_RmsResult> dtoList = entities.stream()
                    .map(Dto13_RmsResult::new)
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
