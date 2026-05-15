package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_CashDaily;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_CashStatement;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashDailyPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementDGSOOPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementEtcPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementPage;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementBankQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementDGSOOQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementEtcQdslRepository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiCashDAILYQdslRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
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
    private final CashStatementDGSOOQdslRepository cashStatementDGSOOQdslRepository;
    private final FiCashDAILYQdslRepository cashDailyQdslRepository;
    private final StoreMasterQdslRepository storeMasterRepository;

    // ── Response 메서드 ──

    public ResponseCashStatementPage findCashStatementsResponse(
            String accyymm, String storeCode, String transactionCategory) {
        ResponseCashStatementPage response = new ResponseCashStatementPage();
        try {
            List<Dto1_CashStatement> dtos = cashStatementBankQdslRepository
                    .search(accyymm, storeCode, transactionCategory)
                    .stream().map(Dto1_CashStatement::new).toList();
            // 점포코드 → 사업단명 enrichment
            Map<String, String> storeNameMap = buildStoreNameMap();
            for (Dto1_CashStatement dto : dtos) {
                dto.setBusinessUnitName(storeNameMap.getOrDefault(dto.getStoreCode(), dto.getStoreCode()));
            }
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
     * MegaNet 기준: 점포코드+등록일자(date) 그룹핑
     */
    public ResponseCashStatementPage findCashStatementUploadStatsResponse(String accyymm) {
        ResponseCashStatementPage response = new ResponseCashStatementPage();
        try {
            List<CashStatementBankTransactionDetail2> all = cashStatementBankQdslRepository.search(accyymm, null, null);
            Map<String, String> storeNameMap = buildStoreNameMap();

            Map<String, List<CashStatementBankTransactionDetail2>> grouped = new LinkedHashMap<>();
            for (CashStatementBankTransactionDetail2 item : all) {
                String dateKey = item.getRegisterDate() != null
                        ? item.getRegisterDate().toLocalDate().toString() : "unknown";
                String key = (item.getStoreCode() != null ? item.getStoreCode() : "") + "|" + dateKey;
                grouped.computeIfAbsent(key, k -> new ArrayList<>()).add(item);
            }

            List<Map<String, Object>> result = new ArrayList<>();
            for (Map.Entry<String, List<CashStatementBankTransactionDetail2>> entry : grouped.entrySet()) {
                String[] parts = entry.getKey().split("\\|", 2);
                String sc = parts[0];
                List<CashStatementBankTransactionDetail2> items = entry.getValue();
                LocalDateTime maxDate = items.stream()
                        .map(CashStatementBankTransactionDetail2::getRegisterDate)
                        .filter(d -> d != null).max(LocalDateTime::compareTo).orElse(null);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("cashMonth", accyymm);
                row.put("businessUnitName", storeNameMap.getOrDefault(sc, sc));
                row.put("uploadDate", maxDate != null ? maxDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "");
                row.put("uploadCount", items.size());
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
            List<Dto1_CashStatement.Etc> dtos = cashStatementEtcQdslRepository
                    .search(accyymm, storeCode, startDate, endDate, accountSubject)
                    .stream().map(Dto1_CashStatement.Etc::new).toList();
            // 점포코드 → 사업단명 enrichment
            Map<String, String> storeNameMap = buildStoreNameMap();
            for (Dto1_CashStatement.Etc dto : dtos) {
                dto.setBusinessUnitName(storeNameMap.getOrDefault(dto.getStoreCode(), dto.getStoreCode()));
            }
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
            List<CashStatementEtcTransactionDetail2> all = cashStatementEtcQdslRepository.search(accyymm, null, null, null, null);
            Map<String, String> storeNameMap = buildStoreNameMap();

            Map<String, List<CashStatementEtcTransactionDetail2>> grouped = new LinkedHashMap<>();
            for (CashStatementEtcTransactionDetail2 item : all) {
                String dateKey = item.getRegisterDate() != null
                        ? item.getRegisterDate().toLocalDate().toString() : "unknown";
                String key = (item.getStoreCode() != null ? item.getStoreCode() : "") + "|" + dateKey;
                grouped.computeIfAbsent(key, k -> new ArrayList<>()).add(item);
            }

            List<Map<String, Object>> result = new ArrayList<>();
            for (Map.Entry<String, List<CashStatementEtcTransactionDetail2>> entry : grouped.entrySet()) {
                String[] parts = entry.getKey().split("\\|", 2);
                String sc = parts[0];
                List<CashStatementEtcTransactionDetail2> items = entry.getValue();
                LocalDateTime maxDate = items.stream()
                        .map(CashStatementEtcTransactionDetail2::getRegisterDate)
                        .filter(d -> d != null).max(LocalDateTime::compareTo).orElse(null);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("paymentMonth", accyymm);
                row.put("businessUnitName", storeNameMap.getOrDefault(sc, sc));
                row.put("uploadDate", maxDate != null ? maxDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) : "");
                row.put("uploadCount", items.size());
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
            List<Dto1_CashStatement.DGSOO> dtos = cashStatementDGSOOQdslRepository.search(performanceMonth, storeCode)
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
            List<Dto1_CashDaily> dtos = cashDailyQdslRepository.search(startDate, endDate, transactionType)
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
}
