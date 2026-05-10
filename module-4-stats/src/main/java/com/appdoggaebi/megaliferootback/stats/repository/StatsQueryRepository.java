package com.appdoggaebi.megaliferootback.stats.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployee;
import com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

@Repository
@Slf4j
public class StatsQueryRepository {

    private final JPAQueryFactory queryFactory;
    private static final int CHUNK_SIZE = 2000;

    public StatsQueryRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ========== CommissionDetailEmployee 조회 ==========

    /**
     * 수수료상세_사원 조회 (청크 분할)
     * @param performanceMonth 업적년월
     * @param employeeCodes 사원코드 Set (null이면 전체)
     * @param partnerCompany 보험사코드 (null이면 전체)
     */
    public List<CommissionDetailEmployee> findCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany) {

        QCommissionDetailEmployee q = QCommissionDetailEmployee.commissionDetailEmployee;

        if (employeeCodes == null) {
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.performanceMonth.eq(performanceMonth));
            if (StringUtils.hasText(partnerCompany)) {
                where.and(q.partnerCompany.eq(partnerCompany));
            }
            return queryFactory.selectFrom(q).where(where).fetch();
        }

        if (employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.performanceMonth.eq(performanceMonth));
            where.and(q.employeeCode.in(chunk));
            if (StringUtils.hasText(partnerCompany)) {
                where.and(q.partnerCompany.eq(partnerCompany));
            }
            result.addAll(queryFactory.selectFrom(q).where(where).fetch());
        }

        log.debug("[PERF-Stats-QDsl] findCommissionDetails: {}건, {}ms (month={}, empCodes={}, isr={})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, employeeCodes.size(), partnerCompany);
        return result;
    }

    // ========== SyClosingEmployeeMaster 조회 ==========

    /**
     * 마감 사원마스터 조회 (청크 분할) — 사원코드별 조직계층 매핑용
     */
    public Map<String, SyClosingEmployeeMaster> findClosingEmployeeMap(
            String performanceMonth, Set<String> employeeCodes) {

        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyMap();

        QSyClosingEmployeeMaster q = QSyClosingEmployeeMaster.syClosingEmployeeMaster;
        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, SyClosingEmployeeMaster> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<SyClosingEmployeeMaster> batch = queryFactory.selectFrom(q)
                    .where(q.performanceMonth.eq(performanceMonth)
                            .and(q.employeeCode.in(chunk)))
                    .fetch();
            for (SyClosingEmployeeMaster e : batch) {
                result.putIfAbsent(e.getEmployeeCode(), e);
            }
        }

        log.debug("[PERF-Stats-QDsl] findClosingEmployeeMap: {}건, {}ms (month={}, codes={})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, employeeCodes.size());
        return result;
    }

    // ========== Employee 조회 ==========

    /**
     * 사원마스터 배치 조회 (청크 분할)
     */
    public Map<String, Employee> findEmployeesByCode(Set<String> employeeCodes) {
        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyMap();

        QEmployee q = QEmployee.employee;
        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, Employee> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<Employee> batch = queryFactory.selectFrom(q)
                    .where(q.employeeCode.in(chunk))
                    .fetch();
            for (Employee e : batch) {
                result.putIfAbsent(e.getEmployeeCode(), e);
            }
        }

        log.debug("[PERF-Stats-QDsl] findEmployeesByCode: {}건, {}ms (codes={})",
                result.size(), System.currentTimeMillis() - start, employeeCodes.size());
        return result;
    }

    // ========== ContractMaster 조회 ==========

    /**
     * 계약마스터 배치 조회 (증권번호 기준 청크 분할) — 납입주기 조회용
     */
    public Map<String, ContractMaster> findContractsByPolicyNumber(Set<String> policyNumbers) {
        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyMap();

        QContractMaster q = QContractMaster.contractMaster;
        List<String> pnList = new ArrayList<>(policyNumbers);
        Map<String, ContractMaster> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < pnList.size(); i += CHUNK_SIZE) {
            List<String> chunk = pnList.subList(i, Math.min(i + CHUNK_SIZE, pnList.size()));
            List<ContractMaster> batch = queryFactory.selectFrom(q)
                    .where(q.policyNumber.in(chunk))
                    .fetch();
            for (ContractMaster cm : batch) {
                result.putIfAbsent(cm.getPolicyNumber(), cm);
            }
        }

        log.debug("[PERF-Stats-QDsl] findContractsByPolicyNumber: {}건, {}ms (policies={})",
                result.size(), System.currentTimeMillis() - start, policyNumbers.size());
        return result;
    }

    // ========== ContractMaster for Ranking ==========

    /**
     * 보험사 실적순위용 계약마스터 조회 (수금사원코드 기준 청크 분할)
     * - isCurrent=true: 계약상태='C01'
     * - isCurrent=false: 계약상태 NOT IN ('C02','C04','C09','C11')
     * - 납입주기 IN ('월납','6월납','연납','년납')
     */
    public List<ContractMaster> findContractsForRanking(
            Set<String> employeeCodes, String dateFrom, String dateTo, boolean isCurrent) {

        QContractMaster q = QContractMaster.contractMaster;
        List<String> allowedPaymentCycles = List.of("월납", "6월납", "연납", "년납");
        List<String> excludedStatuses = List.of("C02", "C04", "C09", "C11");

        if (employeeCodes == null) {
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.contractDate.between(dateFrom, dateTo));
            where.and(q.paymentCycle.in(allowedPaymentCycles));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            return queryFactory.selectFrom(q).where(where).fetch();
        }

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<ContractMaster> result = new ArrayList<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.collectionEmployeeCode.in(chunk));
            where.and(q.contractDate.between(dateFrom, dateTo));
            where.and(q.paymentCycle.in(allowedPaymentCycles));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            result.addAll(queryFactory.selectFrom(q).where(where).fetch());
        }

        log.debug("[PERF-Stats-QDsl] findContractsForRanking: {}건, {}ms (empCodes={}, {}-{}, current={})",
                result.size(), System.currentTimeMillis() - start,
                employeeCodes.size(), dateFrom, dateTo, isCurrent);
        return result;
    }

    // ========== ContractMasterGa for Ranking ==========

    /**
     * GA 계약마스터 조회 (수금사원코드 OR 모집사원코드 합집합, 청크 분할)
     */
    public List<ContractMasterGa> findGaContractsForRanking(
            Set<String> employeeCodes, String dateFrom, String dateTo, boolean isCurrent) {

        QContractMasterGa q = QContractMasterGa.contractMasterGa;
        List<String> excludedStatuses = List.of("C02", "C04", "C09", "C11");

        if (employeeCodes == null) {
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.contractDate.between(dateFrom, dateTo));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            return queryFactory.selectFrom(q).where(where).fetch();
        }

        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, ContractMasterGa> resultMap = new HashMap<>();
        long start = System.currentTimeMillis();

        // 수금사원코드 기준
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.collectionEmployeeCode.in(chunk));
            where.and(q.contractDate.between(dateFrom, dateTo));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            List<ContractMasterGa> batch = queryFactory.selectFrom(q).where(where).fetch();
            for (ContractMasterGa ga : batch) {
                String key = (ga.getPartnerCompany() != null ? ga.getPartnerCompany() : "") + "|" +
                        (ga.getPolicyNumber() != null ? ga.getPolicyNumber() : "") + "|" +
                        (ga.getContractCode() != null ? ga.getContractCode().toString() : "");
                resultMap.putIfAbsent(key, ga);
            }
        }

        // 모집사원코드 기준
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.recruitEmployeeCode.in(chunk));
            where.and(q.contractDate.between(dateFrom, dateTo));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            List<ContractMasterGa> batch = queryFactory.selectFrom(q).where(where).fetch();
            for (ContractMasterGa ga : batch) {
                String key = (ga.getPartnerCompany() != null ? ga.getPartnerCompany() : "") + "|" +
                        (ga.getPolicyNumber() != null ? ga.getPolicyNumber() : "") + "|" +
                        (ga.getContractCode() != null ? ga.getContractCode().toString() : "");
                resultMap.putIfAbsent(key, ga);
            }
        }

        log.debug("[PERF-Stats-QDsl] findGaContractsForRanking: {}건, {}ms (empCodes={}, {}-{}, current={})",
                resultMap.size(), System.currentTimeMillis() - start,
                employeeCodes.size(), dateFrom, dateTo, isCurrent);
        return new ArrayList<>(resultMap.values());
    }
}
