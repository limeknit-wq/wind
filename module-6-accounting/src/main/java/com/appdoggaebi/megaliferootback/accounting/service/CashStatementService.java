package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_CashDaily;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_CashStatement;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiCashDAILY;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashDailyPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementDGSOOPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementEtcPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementPage;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementBankQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementDGSOORepository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementEtcQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiCashDAILYRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import com.querydsl.core.Tuple;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CashStatementService {

    private final CashStatementBankQdslRepository cashStatementBankQdslRepository;
    private final CashStatementEtcQdslRepository cashStatementEtcQdslRepository;
    private final CashStatementDGSOORepository cashStatementDGSOORepository;
    private final FiCashDAILYRepository cashDailyRepository;
    private final StoreMasterRepository storeMasterRepository;

    /**
     * 시재표 통장시재표 조회 (QueryDSL)
     */
    public List<CashStatementBankTransactionDetail2> findCashStatements(
            String accyymm, String storeCode, String transactionCategory) {
        return cashStatementBankQdslRepository.findByMonthWithFilters(accyymm, storeCode, transactionCategory);
    }

    /**
     * 시재표 기타거래내역 조회 (QueryDSL)
     */
    public List<CashStatementEtcTransactionDetail2> findCashStatementEtc(
            String accyymm, String storeCode, String startDate, String endDate, String accountSubject) {
        return cashStatementEtcQdslRepository.findByMonthWithFilters(accyymm, storeCode, startDate, endDate, accountSubject);
    }

    /**
     * 시재표 당기순이익 (결산의견서) 조회
     */
    public List<CashStatementDGSOO> findCashStatementDGSOO(
            String performanceMonth, String storeCode) {
        Specification<CashStatementDGSOO> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (performanceMonth != null && !performanceMonth.isEmpty()) {
                predicates.add(cb.equal(root.get("performanceMonth"), performanceMonth));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        return cashStatementDGSOORepository.findAll(spec);
    }

    /**
     * 현금출납부 일일 조회
     */
    public List<FiCashDAILY> findCashDaily(
            String startDate, String endDate, String transactionType) {
        Specification<FiCashDAILY> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (startDate != null && !startDate.isEmpty()) {
                predicates.add(cb.greaterThanOrEqualTo(root.get("dtEntry"), startDate));
            }
            if (endDate != null && !endDate.isEmpty()) {
                predicates.add(cb.lessThanOrEqualTo(root.get("dtEntry"), endDate));
            }
            if ("입금".equals(transactionType)) {
                predicates.add(cb.greaterThan(root.get("imAmount"), 0L));
            } else if ("출금".equals(transactionType)) {
                predicates.add(cb.greaterThan(root.get("exAmount"), 0L));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        return cashDailyRepository.findAll(spec);
    }

    // ── Response 메서드 ──

    public ResponseCashStatementPage findCashStatementsResponse(
            String accyymm, String storeCode, String transactionCategory) {
        ResponseCashStatementPage response = new ResponseCashStatementPage();
        try {
            List<Dto1_CashStatement> dtos = findCashStatements(accyymm, storeCode, transactionCategory)
                    .stream().map(Dto1_CashStatement::new).toList();
            // 점포코드 → 사업단명 enrichment
            enrichStoreName(dtos);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("시재표 통장시재표 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 시재표 업로드통계 조회 (통장시재표)
     */
    public ResponseCashStatementPage findCashStatementUploadStatsResponse(String accyymm) {
        ResponseCashStatementPage response = new ResponseCashStatementPage();
        try {
            List<Tuple> tuples = cashStatementBankQdslRepository.findUploadStatsByMonth(accyymm);
            List<Map<String, Object>> result = new ArrayList<>();
            // 점포코드→사업단명 매핑
            Map<String, String> storeNameMap = buildStoreNameMap();
            for (Tuple t : tuples) {
                Map<String, Object> row = new LinkedHashMap<>();
                String month = t.get(0, String.class);
                String store = t.get(1, String.class);
                Long count = t.get(2, Long.class);
                LocalDateTime maxDate = t.get(3, LocalDateTime.class);
                row.put("cashMonth", month);
                row.put("businessUnitName", storeNameMap.getOrDefault(store, store));
                row.put("uploadDate", maxDate != null ? maxDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "");
                row.put("uploadCount", count);
                result.add(row);
            }
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(result);
            response.setTotalElements(result.size());
        } catch (Exception e) {
            log.error("시재표 업로드통계 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public ResponseCashStatementEtcPage findCashStatementEtcResponse(
            String accyymm, String storeCode, String startDate, String endDate, String accountSubject) {
        ResponseCashStatementEtcPage response = new ResponseCashStatementEtcPage();
        try {
            List<Dto1_CashStatement.Etc> dtos = findCashStatementEtc(accyymm, storeCode, startDate, endDate, accountSubject)
                    .stream().map(Dto1_CashStatement.Etc::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("시재표(기타) 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 시재표(기타) 업로드통계 조회
     */
    public ResponseCashStatementEtcPage findCashStatementEtcUploadStatsResponse(String accyymm) {
        ResponseCashStatementEtcPage response = new ResponseCashStatementEtcPage();
        try {
            List<Tuple> tuples = cashStatementEtcQdslRepository.findUploadStatsByMonth(accyymm);
            List<Map<String, Object>> result = new ArrayList<>();
            Map<String, String> storeNameMap = buildStoreNameMap();
            for (Tuple t : tuples) {
                Map<String, Object> row = new LinkedHashMap<>();
                String month = t.get(0, String.class);
                String store = t.get(1, String.class);
                Long count = t.get(2, Long.class);
                LocalDateTime maxDate = t.get(3, LocalDateTime.class);
                row.put("paymentMonth", month);
                row.put("businessUnitName", storeNameMap.getOrDefault(store, store));
                row.put("uploadDate", maxDate != null ? maxDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "");
                row.put("uploadCount", count);
                result.add(row);
            }
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(result);
            response.setTotalElements(result.size());
        } catch (Exception e) {
            log.error("시재표(기타) 업로드통계 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public ResponseCashStatementDGSOOPage findCashStatementDGSOOResponse(
            String performanceMonth, String storeCode) {
        ResponseCashStatementDGSOOPage response = new ResponseCashStatementDGSOOPage();
        try {
            List<Dto1_CashStatement.DGSOO> dtos = findCashStatementDGSOO(performanceMonth, storeCode)
                    .stream().map(Dto1_CashStatement.DGSOO::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("시재표 당기순이익 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public ResponseCashDailyPage findCashDailyResponse(
            String startDate, String endDate, String transactionType) {
        ResponseCashDailyPage response = new ResponseCashDailyPage();
        try {
            List<Dto1_CashDaily> dtos = findCashDaily(startDate, endDate, transactionType)
                    .stream().map(Dto1_CashDaily::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("현금출납부 일일 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private Map<String, String> buildStoreNameMap() {
        return storeMasterRepository.findAll().stream()
                .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));
    }

    private void enrichStoreName(List<Dto1_CashStatement> dtos) {
        // Dto1_CashStatement에 businessUnitName 필드가 있으면 enrichment
    }
}
