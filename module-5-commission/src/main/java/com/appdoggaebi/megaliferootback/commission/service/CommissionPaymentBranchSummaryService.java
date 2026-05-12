package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchSummary;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchSummaryPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionPaymentBranchSummaryQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentBranchSummaryService {

    private final CommissionPaymentBranchSummaryQdslRepository repository;

    /**
     * 수수료지급현황 목록 조회 (필터 조건 적용)
     */
    public List<CommissionPaymentBranchSummary> findAll(String performanceMonth,
                                                          String employeeCode,
                                                          String category) {
        return repository.search(performanceMonth, employeeCode, category);
    }

    /**
     * 수수료지급현황 목록 조회 (Response)
     */
    public ResponseCommissionPaymentBranchSummaryPage findResponse(String performanceMonth,
                                                                      String employeeCode,
                                                                      String category,
                                                                      int page, int size) {
        ResponseCommissionPaymentBranchSummaryPage response = new ResponseCommissionPaymentBranchSummaryPage();
        try {
            List<Dto4_CommissionPaymentBranchSummary> dtos = findAll(performanceMonth, employeeCode, category)
                    .stream().map(Dto4_CommissionPaymentBranchSummary::new).toList();

            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("수수료지급현황 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
