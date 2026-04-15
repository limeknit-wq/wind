package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashDaily;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashStatement;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashStatementDGSOO;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashStatementEtc;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiCashDAILY;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashDailyPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementDGSOOPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementEtcPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseCashStatementPage;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementBankTransactionDetail2Repository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementDGSOORepository;
import com.appdoggaebi.megaliferootback.accounting.repository.CashStatementEtcTransactionDetail2Repository;
import com.appdoggaebi.megaliferootback.accounting.repository.FiCashDAILYRepository;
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
public class CashStatementService {

    private final CashStatementBankTransactionDetail2Repository cashStatementRepository;
    private final CashStatementEtcTransactionDetail2Repository cashStatementEtcRepository;
    private final CashStatementDGSOORepository cashStatementDGSOORepository;
    private final FiCashDAILYRepository cashDailyRepository;

    /**
     * 시재표 은행거래내역 조회 (시재년월 + 점포코드 + 거래구분)
     */
    public List<CashStatementBankTransactionDetail2> findCashStatements(
            String accyymm, String storeCode, String transactionCategory) {

        Specification<CashStatementBankTransactionDetail2> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (accyymm != null && !accyymm.isEmpty()) {
                predicates.add(cb.equal(root.get("colUnnamed"), accyymm));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (transactionCategory != null && !transactionCategory.isEmpty()) {
                predicates.add(cb.equal(root.get("transactionCategory"), transactionCategory));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return cashStatementRepository.findAll(spec);
    }

    /**
     * 시재표 기타거래내역 조회 (결재년월 + 점포코드)
     */
    public List<CashStatementEtcTransactionDetail2> findCashStatementEtc(
            String accyymm, String storeCode) {

        Specification<CashStatementEtcTransactionDetail2> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (accyymm != null && !accyymm.isEmpty()) {
                predicates.add(cb.equal(root.get("colUnnamed"), accyymm));
            }
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return cashStatementEtcRepository.findAll(spec);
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
     * 현금출납부 일일 조회 (입금일 범위 + 거래구분)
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

    /**
     * 시재표 은행거래내역 조회 (Response)
     */
    public ResponseCashStatementPage findCashStatementsResponse(
            String accyymm, String storeCode, String transactionCategory) {
        ResponseCashStatementPage response = new ResponseCashStatementPage();
        try {
            List<DtoCashStatement> dtos = findCashStatements(accyymm, storeCode, transactionCategory)
                    .stream().map(DtoCashStatement::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("시재표 은행거래내역 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 시재표 기타거래내역 조회 (Response)
     */
    public ResponseCashStatementEtcPage findCashStatementEtcResponse(
            String accyymm, String storeCode) {
        ResponseCashStatementEtcPage response = new ResponseCashStatementEtcPage();
        try {
            List<DtoCashStatementEtc> dtos = findCashStatementEtc(accyymm, storeCode)
                    .stream().map(DtoCashStatementEtc::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("시재표 기타거래내역 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 시재표 당기순이익 (결산의견서) 조회 (Response)
     */
    public ResponseCashStatementDGSOOPage findCashStatementDGSOOResponse(
            String performanceMonth, String storeCode) {
        ResponseCashStatementDGSOOPage response = new ResponseCashStatementDGSOOPage();
        try {
            List<DtoCashStatementDGSOO> dtos = findCashStatementDGSOO(performanceMonth, storeCode)
                    .stream().map(DtoCashStatementDGSOO::new).toList();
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

    /**
     * 현금출납부 일일 조회 (Response)
     */
    public ResponseCashDailyPage findCashDailyResponse(
            String startDate, String endDate, String transactionType) {
        ResponseCashDailyPage response = new ResponseCashDailyPage();
        try {
            List<DtoCashDaily> dtos = findCashDaily(startDate, endDate, transactionType)
                    .stream().map(DtoCashDaily::new).toList();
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
}
