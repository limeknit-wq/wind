package com.appdoggaebi.megaliferootback.stats.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.Expressions;
import com.querydsl.core.types.dsl.StringExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa.contractMasterGa;
import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployee.employee;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingStoreMaster.syClosingStoreMaster;

/**
 * 통계관리 QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 2000건씩 청크 분할
 * — 수금/모집 사원코드 합집합 패턴: searchCmByBothEmpCodes / searchGaByBothEmpCodes
 */
@Slf4j
@Repository
public class StatsQueryRepository {

    /** 소형 테이블 (마감스냅샷, Employee 등) — 라운드트립 최소화 */
    private static final int CHUNK_SIZE = 2000;
    /** 계약마스터 대형 테이블 — MSSQL 옵티마이저가 인덱스 시크 선택하도록 500 */
    private static final int CM_CHUNK_SIZE = 500;
    private static final List<String> RANKING_PAYMENT_CYCLES = List.of("월납", "6월납", "연납", "년납");
    private static final List<String> EXCLUDED_STATUSES = List.of("C02", "C04", "C09", "C11");

    private final JPAQueryFactory queryFactory;

    public StatsQueryRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ========== ContractMaster 조회 ==========

    /**
     * 업적총괄/보험사별현황용 계약마스터 조회
     * 수금/모집 사원코드 합집합 + 계약일자 범위 + 보험사코드
     */
    public List<ContractMaster> findContractsForPerformance(
            Set<String> empCodes, String dateFrom, String dateTo, String insurerCode) {

        if (empCodes == null || empCodes.isEmpty()) return Collections.emptyList();

        BooleanBuilder base = new BooleanBuilder()
                .and(cmDateGoe(dateFrom))
                .and(cmDateLoe(dateTo))
                .and(cmInsurerEq(insurerCode));

        return searchCmByBothEmpCodes(base, empCodes);
    }

    /**
     * 영업일보/보험사별실적순위/부문별업적순위용 계약마스터 조회
     * 납입주기 IN (월납,6월납,연납,년납) + 계약상태 필터
     * @param isCurrent true=당월(계약상태='C01'), false=전월(NOT IN 'C02','C04','C09','C11')
     * @param insurerCode 보험사코드 (null이면 전체)
     */
    public List<ContractMaster> findContractsForRanking(
            Set<String> empCodes, String dateFrom, String dateTo, boolean isCurrent,
            String insurerCode) {

        BooleanBuilder base = new BooleanBuilder()
                .and(contractMaster.contractDate.between(dateFrom, dateTo))
                .and(contractMaster.paymentCycle.in(RANKING_PAYMENT_CYCLES))
                .and(cmStatusFilter(isCurrent))
                .and(cmInsurerEq(insurerCode));

        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }

        return searchCmByBothEmpCodes(base, empCodes);
    }

    /**
     * 계약마스터 배치 조회 (증권번호 기준) — 납입주기 조회용
     */
    public Map<String, ContractMaster> findContractsByPolicyNumber(Set<String> policyNumbers) {
        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyMap();

        List<String> pnList = new ArrayList<>(policyNumbers);
        Map<String, ContractMaster> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < pnList.size(); i += CHUNK_SIZE) {
            List<String> chunk = pnList.subList(i, Math.min(i + CHUNK_SIZE, pnList.size()));
            queryFactory.selectFrom(contractMaster)
                    .where(contractMaster.policyNumber.in(chunk))
                    .fetch()
                    .forEach(cm -> result.putIfAbsent(cm.getPolicyNumber(), cm));
        }

        log.info("[PERF-Stats] findContractsByPolicyNumber: {}건, {}ms (policies={})",
                result.size(), System.currentTimeMillis() - start, policyNumbers.size());
        return result;
    }

    // ========== ContractMasterGa 조회 ==========

    /**
     * GA 계약마스터 조회 (수금/모집 사원코드 합집합, 청크 분할)
     */
    public List<ContractMasterGa> findGaContractsForRanking(
            Set<String> empCodes, String dateFrom, String dateTo, boolean isCurrent) {

        BooleanBuilder base = new BooleanBuilder()
                .and(contractMasterGa.contractDate.between(dateFrom, dateTo))
                .and(gaStatusFilter(isCurrent));

        if (empCodes == null) {
            return queryFactory.selectFrom(contractMasterGa).where(base).fetch();
        }

        return searchGaByBothEmpCodes(base, empCodes);
    }

    // ========== CommissionDetailEmployee 조회 ==========

    /**
     * 수수료상세_사원 조회 (청크 분할)
     */
    public List<CommissionDetailEmployee> findCommissionDetails(
            String performanceMonth, Set<String> empCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo) {

        BooleanBuilder base = new BooleanBuilder()
                .and(commissionDetailEmployee.performanceMonth.eq(performanceMonth))
                .and(commissionDetailEmployee.commissionType.eq("FC"))
                .and(cdePartnerEq(partnerCompany))
                .and(cdeDateGoe(contractDateFrom))
                .and(cdeDateLoe(contractDateTo));

        if (empCodes == null) {
            return queryFactory.selectFrom(commissionDetailEmployee).where(base).fetch();
        }
        if (empCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(empCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(commissionDetailEmployee)
                    .where(new BooleanBuilder(base).and(commissionDetailEmployee.employeeCode.in(chunk)))
                    .fetch());
        }

        log.info("[PERF-Stats] findCommissionDetails: {}건, {}ms (month={}, empCodes={}, isr={}, date={}-{})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, empCodes.size(), partnerCompany,
                contractDateFrom, contractDateTo);
        return result;
    }

    /**
     * 수수료상세_사원 조회 — 증권번호 기준 (영업일보 최적화용)
     */
    public Map<String, CommissionDetailEmployee> findCommissionMapByPolicyNumbers(
            String performanceMonth, Set<String> policyNumbers) {

        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyMap();

        List<String> pnList = new ArrayList<>(policyNumbers);
        Map<String, CommissionDetailEmployee> result = new HashMap<>();
        long start = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(commissionDetailEmployee.performanceMonth.eq(performanceMonth))
                .and(commissionDetailEmployee.commissionType.eq("FC"));

        for (int i = 0; i < pnList.size(); i += CHUNK_SIZE) {
            List<String> chunk = pnList.subList(i, Math.min(i + CHUNK_SIZE, pnList.size()));
            queryFactory.selectFrom(commissionDetailEmployee)
                    .where(new BooleanBuilder(base).and(commissionDetailEmployee.policyNumber.in(chunk)))
                    .fetch()
                    .forEach(d -> result.putIfAbsent(d.getPolicyNumber(), d));
        }

        log.info("[PERF-Stats] findCommissionMapByPolicyNumbers: {}건, {}ms (month={}, policies={})",
                result.size(), System.currentTimeMillis() - start, performanceMonth, policyNumbers.size());
        return result;
    }

    // ========== SyClosingStoreMaster 조회 ==========

    /**
     * 마감 점포마스터 월도별 전체 조회
     */
    public List<SyClosingStoreMaster> findClosingStores(String performanceMonth) {
        return queryFactory.selectFrom(syClosingStoreMaster)
                .where(syClosingStoreMaster.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    // ========== SyClosingEmployeeMaster 조회 ==========

    /**
     * 마감 사원마스터 조회 — 직상점포코드 기준 (조직필터 BFS 결과 → 소속 사원 조회)
     */
    public List<SyClosingEmployeeMaster> findClosingEmployeesByStoreCode(
            String performanceMonth, Set<String> storeCodes) {

        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(storeCodes);
        List<SyClosingEmployeeMaster> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(syClosingEmployeeMaster)
                    .where(syClosingEmployeeMaster.performanceMonth.eq(performanceMonth),
                            syClosingEmployeeMaster.directStoreCode.in(chunk))
                    .fetch());
        }
        return result;
    }

    /**
     * 마감 사원마스터 조회 (청크 분할) — 사원코드별 조직계층 매핑용
     */
    public Map<String, SyClosingEmployeeMaster> findClosingEmployeeMap(
            String performanceMonth, Set<String> employeeCodes) {

        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyMap();

        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, SyClosingEmployeeMaster> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(syClosingEmployeeMaster)
                    .where(syClosingEmployeeMaster.performanceMonth.eq(performanceMonth),
                            syClosingEmployeeMaster.employeeCode.in(chunk))
                    .fetch()
                    .forEach(e -> result.putIfAbsent(e.getEmployeeCode(), e));
        }

        log.info("[PERF-Stats] findClosingEmployeeMap: {}건, {}ms (month={}, codes={})",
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

        List<String> codeList = new ArrayList<>(employeeCodes);
        Map<String, Employee> result = new HashMap<>();
        long start = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(employee)
                    .where(employee.employeeCode.in(chunk))
                    .fetch()
                    .forEach(e -> result.putIfAbsent(e.getEmployeeCode(), e));
        }

        log.info("[PERF-Stats] findEmployeesByCode: {}건, {}ms (codes={})",
                result.size(), System.currentTimeMillis() - start, employeeCodes.size());
        return result;
    }

    // ========== 수금+모집 합집합 청크 조회 (공통 패턴) ==========

    /**
     * ContractMaster 수금+모집 사원코드 합집합 청크 조회
     * composite key (보험사코드|증권번호) 기준 중복 제거
     */
    private List<ContractMaster> searchCmByBothEmpCodes(BooleanBuilder base, Set<String> empCodes) {
        List<String> codeList = new ArrayList<>(empCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        long start = System.currentTimeMillis();

        // 수금사원코드
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(contractMaster)
                    .where(new BooleanBuilder(base).and(contractMaster.collectionEmployeeCode.in(chunk)))
                    .fetch()
                    .forEach(cm -> merged.putIfAbsent(cmKey(cm), cm));
        }
        // 모집사원코드
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(contractMaster)
                    .where(new BooleanBuilder(base).and(contractMaster.recruitEmployeeCode.in(chunk)))
                    .fetch()
                    .forEach(cm -> merged.putIfAbsent(cmKey(cm), cm));
        }

        log.info("[PERF-Stats] CM 수금+모집: {}건, {}ms (empCodes={})",
                merged.size(), System.currentTimeMillis() - start, empCodes.size());
        return new ArrayList<>(merged.values());
    }

    /**
     * ContractMasterGa 수금+모집 사원코드 합집합 청크 조회
     * composite key (보험사코드|증권번호|계약코드) 기준 중복 제거
     */
    private List<ContractMasterGa> searchGaByBothEmpCodes(BooleanBuilder base, Set<String> empCodes) {
        List<String> codeList = new ArrayList<>(empCodes);
        LinkedHashMap<String, ContractMasterGa> merged = new LinkedHashMap<>();
        long start = System.currentTimeMillis();

        // 수금사원코드
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(contractMasterGa)
                    .where(new BooleanBuilder(base).and(contractMasterGa.collectionEmployeeCode.in(chunk)))
                    .fetch()
                    .forEach(ga -> merged.putIfAbsent(gaKey(ga), ga));
        }
        // 모집사원코드
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(contractMasterGa)
                    .where(new BooleanBuilder(base).and(contractMasterGa.recruitEmployeeCode.in(chunk)))
                    .fetch()
                    .forEach(ga -> merged.putIfAbsent(gaKey(ga), ga));
        }

        log.info("[PERF-Stats] GA 수금+모집: {}건, {}ms (empCodes={})",
                merged.size(), System.currentTimeMillis() - start, empCodes.size());
        return new ArrayList<>(merged.values());
    }

    // ========== 키 추출 ==========

    private static String cmKey(ContractMaster cm) {
        return (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode() : "") + "|" +
                (cm.getPolicyNumber() != null ? cm.getPolicyNumber() : "");
    }

    private static String gaKey(ContractMasterGa ga) {
        return (ga.getPartnerCompany() != null ? ga.getPartnerCompany() : "") + "|" +
                (ga.getPolicyNumber() != null ? ga.getPolicyNumber() : "") + "|" +
                (ga.getContractCode() != null ? ga.getContractCode().toString() : "");
    }

    // ========== ContractMaster 필터 조건 ==========

    /** 계약일자 >= (REPLACE로 하이픈 정규화) */
    private static BooleanExpression cmDateGoe(String date) {
        if (date == null || date.isBlank()) return null;
        StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", contractMaster.contractDate);
        return dateNorm.goe(date.replace("-", ""));
    }

    /** 계약일자 <= (REPLACE로 하이픈 정규화) */
    private static BooleanExpression cmDateLoe(String date) {
        if (date == null || date.isBlank()) return null;
        StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')", contractMaster.contractDate);
        return dateNorm.loe(date.replace("-", ""));
    }

    /** 보험사코드 = */
    private static BooleanExpression cmInsurerEq(String val) {
        return val != null && !val.isBlank() ? contractMaster.insuranceCompanyCode.eq(val) : null;
    }

    /** 계약상태 필터 (당월: C01, 전월: NOT IN excluded) */
    private static BooleanExpression cmStatusFilter(boolean isCurrent) {
        return isCurrent
                ? contractMaster.contractStatus.eq("C01")
                : contractMaster.contractStatus.notIn(EXCLUDED_STATUSES);
    }

    // ========== ContractMasterGa 필터 조건 ==========

    private static BooleanExpression gaStatusFilter(boolean isCurrent) {
        return isCurrent
                ? contractMasterGa.contractStatus.eq("C01")
                : contractMasterGa.contractStatus.notIn(EXCLUDED_STATUSES);
    }

    // ========== CommissionDetailEmployee 필터 조건 ==========

    private static BooleanExpression cdePartnerEq(String val) {
        return val != null && !val.isBlank() ? commissionDetailEmployee.partnerCompany.eq(val) : null;
    }

    /** CDE 계약일자 >= (REPLACE로 하이픈 정규화) */
    private static BooleanExpression cdeDateGoe(String date) {
        if (date == null || date.isBlank()) return null;
        StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')",
                commissionDetailEmployee.contractDate);
        return dateNorm.goe(date.replace("-", ""));
    }

    /** CDE 계약일자 <= (REPLACE로 하이픈 정규화) */
    private static BooleanExpression cdeDateLoe(String date) {
        if (date == null || date.isBlank()) return null;
        StringExpression dateNorm = Expressions.stringTemplate("REPLACE({0}, '-', '')",
                commissionDetailEmployee.contractDate);
        return dateNorm.loe(date.replace("-", ""));
    }
}
