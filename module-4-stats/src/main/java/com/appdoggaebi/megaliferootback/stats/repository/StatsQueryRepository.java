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
import com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.Expressions;
import com.querydsl.core.types.dsl.StringExpression;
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
     * @param contractDateFrom 계약일자 시작 (nullable, YYYYMMDD)
     * @param contractDateTo 계약일자 종료 (nullable, YYYYMMDD)
     */
    public List<CommissionDetailEmployee> findCommissionDetails(
            String performanceMonth, Set<String> employeeCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo) {

        QCommissionDetailEmployee q = QCommissionDetailEmployee.commissionDetailEmployee;

        if (employeeCodes == null) {
            BooleanBuilder where = buildCommissionWhere(q, performanceMonth, partnerCompany,
                    contractDateFrom, contractDateTo);
            return queryFactory.selectFrom(q).where(where).fetch();
        }

        if (employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = buildCommissionWhere(q, performanceMonth, partnerCompany,
                    contractDateFrom, contractDateTo);
            where.and(q.employeeCode.in(chunk));
            result.addAll(queryFactory.selectFrom(q).where(where).fetch());
        }

        log.debug("[PERF-Stats-QDsl] findCommissionDetails: {}건, {}ms (month={}, empCodes={}, isr={}, date={}-{})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, employeeCodes.size(), partnerCompany,
                contractDateFrom, contractDateTo);
        return result;
    }

    private BooleanBuilder buildCommissionWhere(QCommissionDetailEmployee q,
            String performanceMonth, String partnerCompany,
            String contractDateFrom, String contractDateTo) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(q.performanceMonth.eq(performanceMonth));
        where.and(q.commissionType.eq("FC"));
        if (StringUtils.hasText(partnerCompany)) {
            where.and(q.partnerCompany.eq(partnerCompany));
        }
        if (StringUtils.hasText(contractDateFrom)) {
            // DB 계약일자가 YYYYMMDD 또는 YYYY-MM-DD 혼재 → 하이픈 제거 후 YYYYMMDD로 비교
            String fromClean = contractDateFrom.replace("-", "");
            StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
            where.and(dateNorm.goe(fromClean));
        }
        if (StringUtils.hasText(contractDateTo)) {
            String toClean = contractDateTo.replace("-", "");
            StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
            where.and(dateNorm.loe(toClean));
        }
        return where;
    }

    /**
     * YYYYMMDD → YYYY-MM-DD 변환 (DB 저장 형식에 맞춤)
     * 이미 하이픈이 있으면 그대로 반환
     */
    private String normalizeDate(String date) {
        if (date == null) return null;
        String clean = date.replace("-", "");
        if (clean.length() == 8) {
            return clean.substring(0, 4) + "-" + clean.substring(4, 6) + "-" + clean.substring(6, 8);
        }
        return date;
    }

    // ========== CommissionDetailEmployee 증권번호 기반 조회 (최적화) ==========

    /**
     * 수수료상세_사원 조회 — 증권번호 기준 (영업일보 최적화용)
     * empCodes 2695개 → policyNumbers 1102개로 조회 범위 축소
     */
    public Map<String, CommissionDetailEmployee> findCommissionMapByPolicyNumbers(
            String performanceMonth, Set<String> policyNumbers) {

        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyMap();

        QCommissionDetailEmployee q = QCommissionDetailEmployee.commissionDetailEmployee;
        List<String> pnList = new ArrayList<>(policyNumbers);
        Map<String, CommissionDetailEmployee> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < pnList.size(); i += CHUNK_SIZE) {
            List<String> chunk = pnList.subList(i, Math.min(i + CHUNK_SIZE, pnList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.performanceMonth.eq(performanceMonth));
            where.and(q.commissionType.eq("FC"));
            where.and(q.policyNumber.in(chunk));
            List<CommissionDetailEmployee> batch = queryFactory.selectFrom(q).where(where).fetch();
            for (CommissionDetailEmployee d : batch) {
                result.putIfAbsent(d.getPolicyNumber(), d);
            }
        }

        log.debug("[PERF-Stats-QDsl] findCommissionMapByPolicyNumbers: {}건, {}ms (month={}, policies={})",
                result.size(), System.currentTimeMillis() - start, performanceMonth, policyNumbers.size());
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

    // ========== SyClosingStoreMaster 조회 ==========

    /**
     * 마감 점포마스터 월도별 전체 조회
     */
    public List<SyClosingStoreMaster> findClosingStores(String performanceMonth) {
        QSyClosingStoreMaster q = QSyClosingStoreMaster.syClosingStoreMaster;
        return queryFactory.selectFrom(q)
                .where(q.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    /**
     * 마감 사원마스터 조회 — 직상점포코드 기준 (조직필터 BFS 결과 → 소속 사원 조회)
     */
    public List<SyClosingEmployeeMaster> findClosingEmployeesByStoreCode(
            String performanceMonth, Set<String> storeCodes) {
        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        QSyClosingEmployeeMaster q = QSyClosingEmployeeMaster.syClosingEmployeeMaster;
        List<String> codeList = new ArrayList<>(storeCodes);
        List<SyClosingEmployeeMaster> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(q)
                    .where(q.performanceMonth.eq(performanceMonth)
                            .and(q.directStoreCode.in(chunk)))
                    .fetch());
        }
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
     * 업적총괄용 계약마스터 조회 (수금/모집 사원코드 합집합 + 계약일자 범위 + 보험사코드)
     */
    public List<ContractMaster> findContractsForPerformance(
            Set<String> employeeCodes, String dateFrom, String dateTo, String insurerCode) {

        QContractMaster q = QContractMaster.contractMaster;

        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, ContractMaster> resultMap = new HashMap<>();
        long start = System.currentTimeMillis();

        // 수금사원코드 기준
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.collectionEmployeeCode.in(chunk));
            if (StringUtils.hasText(dateFrom)) {
                StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
                where.and(dateNorm.goe(dateFrom.replace("-", "")));
            }
            if (StringUtils.hasText(dateTo)) {
                StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
                where.and(dateNorm.loe(dateTo.replace("-", "")));
            }
            if (StringUtils.hasText(insurerCode)) {
                where.and(q.insuranceCompanyCode.eq(insurerCode));
            }
            for (ContractMaster cm : queryFactory.selectFrom(q).where(where).fetch()) {
                String key = (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode() : "") + "|" +
                        (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
                resultMap.putIfAbsent(key, cm);
            }
        }

        // 모집사원코드 기준
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.recruitEmployeeCode.in(chunk));
            if (StringUtils.hasText(dateFrom)) {
                StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
                where.and(dateNorm.goe(dateFrom.replace("-", "")));
            }
            if (StringUtils.hasText(dateTo)) {
                StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", q.contractDate);
                where.and(dateNorm.loe(dateTo.replace("-", "")));
            }
            if (StringUtils.hasText(insurerCode)) {
                where.and(q.insuranceCompanyCode.eq(insurerCode));
            }
            for (ContractMaster cm : queryFactory.selectFrom(q).where(where).fetch()) {
                String key = (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode() : "") + "|" +
                        (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
                resultMap.putIfAbsent(key, cm);
            }
        }

        log.debug("[PERF-Stats-QDsl] findContractsForPerformance: {}건, {}ms (empCodes={}, {}-{}, isr={})",
                resultMap.size(), System.currentTimeMillis() - start,
                employeeCodes.size(), dateFrom, dateTo, insurerCode);
        return new ArrayList<>(resultMap.values());
    }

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
    /**
     * 계약마스터 조회 (수금사원코드 OR 모집사원코드 합집합, 청크 분할)
     * MegaNet SP와 동일하게 양쪽 사원코드로 조회 후 composite key로 중복 제거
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
        Map<String, ContractMaster> resultMap = new HashMap<>();
        long start = System.currentTimeMillis();

        // 수금사원코드 기준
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
            for (ContractMaster cm : queryFactory.selectFrom(q).where(where).fetch()) {
                String key = (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode() : "") + "|" +
                        (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
                resultMap.putIfAbsent(key, cm);
            }
        }

        // 모집사원코드 기준
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder where = new BooleanBuilder();
            where.and(q.recruitEmployeeCode.in(chunk));
            where.and(q.contractDate.between(dateFrom, dateTo));
            where.and(q.paymentCycle.in(allowedPaymentCycles));
            if (isCurrent) {
                where.and(q.contractStatus.eq("C01"));
            } else {
                where.and(q.contractStatus.notIn(excludedStatuses));
            }
            for (ContractMaster cm : queryFactory.selectFrom(q).where(where).fetch()) {
                String key = (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode() : "") + "|" +
                        (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
                resultMap.putIfAbsent(key, cm);
            }
        }

        List<ContractMaster> result = new ArrayList<>(resultMap.values());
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
