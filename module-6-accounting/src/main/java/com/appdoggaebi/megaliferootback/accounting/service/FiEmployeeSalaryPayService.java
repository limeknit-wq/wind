package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto2_FiEmployeeSalaryPay;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiEMPLOYEESALARYPay;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFiEmployeeSalaryPayPage;
import com.appdoggaebi.megaliferootback.accounting.repository.FiEMPLOYEESALARYPayRepository;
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
public class FiEmployeeSalaryPayService {

    private final FiEMPLOYEESALARYPayRepository repository;

    /**
     * FC소득내역 목록 조회 (필터 조건 적용)
     */
    public List<FiEMPLOYEESALARYPay> findAll(String payYymm, String cdDept) {

        Specification<FiEMPLOYEESALARYPay> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (payYymm != null && !payYymm.isEmpty()) {
                predicates.add(cb.equal(root.get("payYymm"), payYymm));
            }
            if (cdDept != null && !cdDept.isEmpty()) {
                predicates.add(cb.like(root.get("cdDept"), cdDept + "%"));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return repository.findAll(spec);
    }

    /**
     * FC소득내역 목록 조회 (Response)
     */
    public ResponseFiEmployeeSalaryPayPage findResponse(String payYymm, String cdDept,
                                                          int page, int size) {
        ResponseFiEmployeeSalaryPayPage response = new ResponseFiEmployeeSalaryPayPage();
        try {
            List<Dto2_FiEmployeeSalaryPay> dtos = findAll(payYymm, cdDept)
                    .stream().map(Dto2_FiEmployeeSalaryPay::new).toList();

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
            log.error("FC소득내역 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
