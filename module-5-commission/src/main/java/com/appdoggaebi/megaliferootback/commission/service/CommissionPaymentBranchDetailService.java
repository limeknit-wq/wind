package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionPaymentBranchDetailRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentBranchDetailService {

    private final CommissionPaymentBranchDetailRepository repository;

    /**
     * FC수당내역 목록 조회 (필터 조건 적용)
     */
    public List<CommissionPaymentBranchDetail> findAll(String performanceMonth,
                                                        String headquartersCode,
                                                        String branchCode,
                                                        String subBranchCode) {

        Specification<CommissionPaymentBranchDetail> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (performanceMonth != null && !performanceMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("performanceMonth"), performanceMonth));
            }
            if (headquartersCode != null && !headquartersCode.isEmpty()) {
                predicates.add(cb.like(root.get("employeeCode"), headquartersCode + "%"));
            }
            if (branchCode != null && !branchCode.isEmpty()) {
                predicates.add(cb.like(root.get("employeeCode"), branchCode + "%"));
            }
            if (subBranchCode != null && !subBranchCode.isEmpty()) {
                predicates.add(cb.like(root.get("employeeCode"), subBranchCode + "%"));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return repository.findAll(spec);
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
