package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto3_PayBusinessSDDeclaration;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayBusinessSDDeclarationPage;
import com.appdoggaebi.megaliferootback.commission.repository.PayBusinessSDDeclarationRepository;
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
public class PayBusinessSDDeclarationService {

    private final PayBusinessSDDeclarationRepository repository;

    /**
     * 사업소득 지급명세서제출 목록 조회 (필터 조건 적용)
     */
    public List<PayBusinessSDDeclaration> findAll(String payment) {

        Specification<PayBusinessSDDeclaration> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (payment != null && !payment.isEmpty()) {
                predicates.add(cb.equal(root.get("payment"), payment));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return repository.findAll(spec);
    }

    /**
     * 사업소득 지급명세서제출 목록 조회 (Response)
     */
    public ResponsePayBusinessSDDeclarationPage findResponse(String payment,
                                                                int page, int size) {
        ResponsePayBusinessSDDeclarationPage response = new ResponsePayBusinessSDDeclarationPage();
        try {
            List<Dto3_PayBusinessSDDeclaration> dtos = findAll(payment)
                    .stream().map(Dto3_PayBusinessSDDeclaration::new).toList();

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
            log.error("사업소득 지급명세서제출 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
