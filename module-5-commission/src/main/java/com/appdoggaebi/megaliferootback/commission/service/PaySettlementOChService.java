package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto0_PayCommissionException2;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayCommissionException2Page;
import com.appdoggaebi.megaliferootback.commission.repository.PayCommissionException2QdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * 예외처리(기타지급,공제) — Pay_수수료_예외처리2 테이블 기준
 * SP/인라인 SQL(PayEtcDeductIncome_MegaNet_s)과 동일 테이블
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PaySettlementOChService {

    private final PayCommissionException2QdslRepository repository;

    /**
     * 예외처리 목록 조회
     */
    public ResponsePayCommissionException2Page findResponse(
            String performanceMonth, String storeCode,
            int page, int size) {

        ResponsePayCommissionException2Page response = new ResponsePayCommissionException2Page();
        try {
            List<PayCommissionException2> entities = repository.search(
                    performanceMonth, storeCode, null, null, null);

            List<Dto0_PayCommissionException2> dtos = entities.stream()
                    .map(Dto0_PayCommissionException2::new).toList();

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
            log.error("예외처리 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
