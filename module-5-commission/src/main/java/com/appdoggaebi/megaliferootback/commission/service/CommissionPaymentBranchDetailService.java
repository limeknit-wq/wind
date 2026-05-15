package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionPaymentBranchDetailQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentBranchDetailService {

    private final CommissionPaymentBranchDetailQdslRepository repository;

    /**
     * FC수당내역 목록 조회 (필터 조건 적용)
     */
    public List<CommissionPaymentBranchDetail> findAll(String performanceMonth,
                                                        String headquartersCode,
                                                        String branchCode,
                                                        String subBranchCode) {
        return repository.search(performanceMonth, null, headquartersCode, branchCode, subBranchCode);
    }

    /**
     * FC수당내역 목록 조회 (Response)
     */
    public ResponseCommissionPaymentBranchDetailPage findResponse(String performanceMonth,
                                                                    String headquartersCode,
                                                                    String branchCode,
                                                                    String subBranchCode,
                                                                    int page, int size) {
        ResponseCommissionPaymentBranchDetailPage response = new ResponseCommissionPaymentBranchDetailPage();
        try {
            List<Dto4_CommissionPaymentBranchDetail> dtos = findAll(performanceMonth, headquartersCode, branchCode, subBranchCode)
                    .stream().map(Dto4_CommissionPaymentBranchDetail::new).toList();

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
            log.error("FC수당내역 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
