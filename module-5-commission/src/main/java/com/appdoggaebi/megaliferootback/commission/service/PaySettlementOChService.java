package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto0_PaySettlementOCh;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaySettlementOChPage;
import com.appdoggaebi.megaliferootback.commission.repository.PaySettlementOChRepository;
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
public class PaySettlementOChService {

    private final PaySettlementOChRepository repository;

    /**
     * 소득정산 목록 조회 (필터 조건 적용)
     */
    public List<PaySettlementOCh> findAll(String performanceMonth, String storeCode) {

        Specification<PaySettlementOCh> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (performanceMonth != null && !performanceMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("performanceMonth"), performanceMonth));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return repository.findAll(spec);
    }

    /**
     * 소득정산 목록 조회 (Response)
     */
    public ResponsePaySettlementOChPage findResponse(String performanceMonth, String storeCode,
                                                       int page, int size) {
        ResponsePaySettlementOChPage response = new ResponsePaySettlementOChPage();
        try {
            List<Dto0_PaySettlementOCh> dtos = findAll(performanceMonth, storeCode)
                    .stream().map(Dto0_PaySettlementOCh::new).toList();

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
            log.error("소득정산 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
