package com.appdoggaebi.megaliferootback.system.service;

import com.appdoggaebi.megaliferootback.system.domain.dto.DtoIsIncomeClose;
import com.appdoggaebi.megaliferootback.system.domain.entity.IsINCOMECLOSE;
import com.appdoggaebi.megaliferootback.system.domain.response.ResponseIsIncomeClosePage;
import com.appdoggaebi.megaliferootback.system.repository.IsINCOMECLOSERepository;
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
public class IsIncomeCloseService {

    private final IsINCOMECLOSERepository repository;

    /**
     * 소득정산대장 목록 조회 (필터 조건 적용)
     */
    public List<IsINCOMECLOSE> findAll(String accyymm, String cdCompany) {

        Specification<IsINCOMECLOSE> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (accyymm != null && !accyymm.isEmpty()) {
                predicates.add(cb.equal(root.get("accyymm"), accyymm));
            }
            if (cdCompany != null && !cdCompany.isEmpty()) {
                predicates.add(cb.equal(root.get("cdCompany"), cdCompany));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return repository.findAll(spec);
    }

    /**
     * 소득정산대장 목록 조회 (Response)
     */
    public ResponseIsIncomeClosePage findResponse(String accyymm, String cdCompany,
                                                    int page, int size) {
        ResponseIsIncomeClosePage response = new ResponseIsIncomeClosePage();
        try {
            List<DtoIsIncomeClose> dtos = findAll(accyymm, cdCompany)
                    .stream().map(DtoIsIncomeClose::new).toList();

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
            log.error("소득정산대장 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
