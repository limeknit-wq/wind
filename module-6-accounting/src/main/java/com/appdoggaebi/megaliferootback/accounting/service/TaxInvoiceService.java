package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationGSSPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationTaxGSSPage;
import com.appdoggaebi.megaliferootback.accounting.repository.HJDeclarationGSSRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.HJDeclarationTaxGSSRepository;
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
public class TaxInvoiceService {

    private final HJDeclarationGSSRepository gssRepository;
    private final HJDeclarationTaxGSSRepository taxGssRepository;

    /**
     * 확정신고 계산서 (발행의뢰서) 조회
     */
    public List<HJDeclarationGSS> findDeclarationGSS(String confirmedMonth, String storeCode) {
        Specification<HJDeclarationGSS> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (confirmedMonth != null && !confirmedMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("colUnnamed"), confirmedMonth));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        return gssRepository.findAll(spec);
    }

    /**
     * 확정신고 세금계산서 (대금청구서) 조회
     */
    public List<HJDeclarationTaxGSS> findDeclarationTaxGSS(String confirmedMonth, String storeCode,
                                                              String category) {
        Specification<HJDeclarationTaxGSS> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (confirmedMonth != null && !confirmedMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("colUnnamed"), confirmedMonth));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (category != null && !category.isEmpty()) {
                predicates.add(cb.equal(root.get("Category"), category));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        return taxGssRepository.findAll(spec);
    }

    /**
     * 발행의뢰서 조회 (Response)
     */
    public ResponseDeclarationGSSPage findDeclarationGSSResponse(String confirmedMonth, String storeCode) {
        ResponseDeclarationGSSPage response = new ResponseDeclarationGSSPage();
        try {
            List<Dto1_DeclarationGSS> dtos = findDeclarationGSS(confirmedMonth, storeCode)
                    .stream().map(Dto1_DeclarationGSS::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("발행의뢰서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 세금계산서 (대금청구서) 조회 (Response)
     */
    public ResponseDeclarationTaxGSSPage findDeclarationTaxGSSResponse(String confirmedMonth,
                                                                        String storeCode,
                                                                        String category) {
        ResponseDeclarationTaxGSSPage response = new ResponseDeclarationTaxGSSPage();
        try {
            List<Dto1_DeclarationTaxGSS> dtos = findDeclarationTaxGSS(confirmedMonth, storeCode, category)
                    .stream().map(Dto1_DeclarationTaxGSS::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("세금계산서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
