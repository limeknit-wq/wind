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
    /** 계약마스터 대형 테이블 — 업적총괄/보험사별현황 청크 분할용 */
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
     * 필터가 적어 결과 세트가 큰 쿼리 → 청크 IN + between 직접비교(인덱스 활용)
     */
    public List<ContractMaster> findContractsForPerformance(
            Set<String> empCodes, String dateFrom, String dateTo, String insurerCode) {

        if (empCodes == null || empCodes.isEmpty()) return Collections.emptyList();

        // REPLACE() 대신 between 직접 비교 → 복합 인덱스 (계약일자, 사원코드) 활용
        String cleanFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
        String cleanTo = dateTo != null ? dateTo.replace("-", "") : null;

        BooleanBuilder base = new BooleanBuilder()
                .and(cmInsurerEq(insurerCode));
        if (cleanFrom != null && cleanTo != null) {
            base.and(contractMaster.contractDate.between(cleanFrom, cleanTo));
        } else if (cleanFrom != null) {
            base.and(contractMaster.contractDate.goe(cleanFrom));
        } else if (cleanTo != null) {
            base.and(contractMaster.contractDate.loe(cleanTo));
        }

        return searchCmByBothEmpCodes(base, empCodes);
    }

    /**
     * 업적총괄/보험사별현황/월별업적현황용 계약마스터 조회 — 확장 필터
     * insurerType: "생보"→ISR1%, "손보"→ISR2%
     * paymentCycle: 납입주기 (월납, 연납 등)
     * employeeCode: 수금 OR 모집 사원코드 일치
     */
    public List<ContractMaster> findContractsForPerformance(
            Set<String> empCodes, String dateFrom, String dateTo, String insurerCode,
            String insurerType, String contractStatus, String productType,
            String paymentCycle, String employeeCode) {

        if (empCodes == null || empCodes.isEmpty()) return Collections.emptyList();

        String cleanFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
        String cleanTo = dateTo != null ? dateTo.replace("-", "") : null;

        BooleanBuilder base = new BooleanBuilder()
                .and(cmInsurerEq(insurerCode))
                .and(cmInsurerType(insurerType))
                .and(cmContractStatusEq(contractStatus))
                .and(cmContractTypeEq(productType))
                .and(cmPaymentCycleEq(paymentCycle))
                .and(cmEmployeeCodeEq(employeeCode));
        if (cleanFrom != null && cleanTo != null) {
            base.and(contractMaster.contractDate.between(cleanFrom, cleanTo));
        } else if (cleanFrom != null) {
            base.and(contractMaster.contractDate.goe(cleanFrom));
        } else if (cleanTo != null) {
            base.and(contractMaster.contractDate.loe(cleanTo));
        }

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
        return findContractsForRanking(empCodes, dateFrom, dateTo, isCurrent, insurerCode, null, null);
    }

    /**
     * 보험사별실적순위 통합조회용 — 계약상태 필터 없이 (Java에서 당월/전월 분리)
     * 납입주기 IN (월납,6월납,연납,년납)만 적용
     */
    public List<ContractMaster> findContractsForRankingNoStatus(
            Set<String> empCodes, String dateFrom, String dateTo, String insurerCode) {

        BooleanBuilder base = new BooleanBuilder()
                .and(contractMaster.contractDate.between(dateFrom, dateTo))
                .and(contractMaster.paymentCycle.in(RANKING_PAYMENT_CYCLES))
                .and(cmInsurerEq(insurerCode));

        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }
        return searchCmByBothEmpCodes(base, empCodes);
    }

    /**
     * 영업일보/보험사별실적순위/부문별업적순위용 계약마스터 조회 — 확장 필터
     */
    public List<ContractMaster> findContractsForRanking(
            Set<String> empCodes, String dateFrom, String dateTo, boolean isCurrent,
            String insurerCode, String insurerType, String productType) {

        BooleanBuilder base = new BooleanBuilder()
                .and(contractMaster.contractDate.between(dateFrom, dateTo))
                .and(contractMaster.paymentCycle.in(RANKING_PAYMENT_CYCLES))
                .and(cmStatusFilter(isCurrent))
                .and(cmInsurerEq(insurerCode))
                .and(cmInsurerType(insurerType))
                .and(cmContractTypeEq(productType));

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
     * 수수료상세_사원 조회 (청크 분할) — 보험사유형/납입방법 추가 필터
     */
    public List<CommissionDetailEmployee> findCommissionDetails(
            String performanceMonth, Set<String> empCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo,
            String insurerType, String paymentMethod) {

        BooleanBuilder base = new BooleanBuilder()
                .and(commissionDetailEmployee.performanceMonth.eq(performanceMonth))
                .and(commissionDetailEmployee.commissionType.eq("FC"))
                .and(cdePartnerEq(partnerCompany))
                .and(cdeDateGoe(contractDateFrom))
                .and(cdeDateLoe(contractDateTo))
                .and(cdeInsurerType(insurerType))
                .and(cdePaymentMethodEq(paymentMethod));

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

        log.info("[PERF-Stats] findCommissionDetails(ext): {}건, {}ms (month={}, empCodes={}, isr={}, date={}-{}, insurerType={}, paymentMethod={})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, empCodes.size(), partnerCompany,
                contractDateFrom, contractDateTo, insurerType, paymentMethod);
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
     * allStoreCount 파라미터: 해당 월도의 전체 점포 수 (루트 조직이면 IN 없이 월도만으로 전체 조회)
     */
    public List<SyClosingEmployeeMaster> findClosingEmployeesByStoreCode(
            String performanceMonth, Set<String> storeCodes, int allStoreCount) {

        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        long start = System.currentTimeMillis();

        // 루트 조직 최적화: descendants == 전체 점포 → IN절 없이 월도만으로 전체 조회
        if (storeCodes.size() >= allStoreCount) {
            List<SyClosingEmployeeMaster> result = queryFactory.selectFrom(syClosingEmployeeMaster)
                    .where(syClosingEmployeeMaster.performanceMonth.eq(performanceMonth))
                    .fetch();
            log.info("[PERF-Stats] findClosingEmployees 전체: {}건, {}ms (루트 조직 최적화)",
                    result.size(), System.currentTimeMillis() - start);
            return result;
        }

        List<String> codeList = new ArrayList<>(storeCodes);
        List<SyClosingEmployeeMaster> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(syClosingEmployeeMaster)
                    .where(syClosingEmployeeMaster.performanceMonth.eq(performanceMonth),
                            syClosingEmployeeMaster.directStoreCode.in(chunk))
                    .fetch());
        }

        log.info("[PERF-Stats] findClosingEmployees 필터: {}건, {}ms (stores={})",
                result.size(), System.currentTimeMillis() - start, storeCodes.size());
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
     * ContractMaster 수금+모집 사원코드 합집합 조회 — 단일 쿼리 + Java 필터
     * 영업일보/보험사별실적순위/부문별업적순위용: 날짜+납입주기+계약상태 조건으로 결과 ~2만건 이하
     * IN절 12회 라운드트립(각 1~2초)보다 1회 쿼리(~3초)+Java필터가 빠름
     * composite key (보험사코드|증권번호) 기준 중복 제거
     */
    private List<ContractMaster> searchCmByBothEmpCodes(BooleanBuilder base, Set<String> empCodes) {
        long start = System.currentTimeMillis();

        List<ContractMaster> all = queryFactory.selectFrom(contractMaster).where(base).fetch();
        long queryTime = System.currentTimeMillis() - start;

        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        for (ContractMaster cm : all) {
            String collEmp = cm.getCollectionEmployeeCode();
            String recEmp = cm.getRecruitEmployeeCode();
            if ((collEmp != null && empCodes.contains(collEmp)) ||
                    (recEmp != null && empCodes.contains(recEmp))) {
                merged.putIfAbsent(cmKey(cm), cm);
            }
        }

        log.info("[PERF-Stats] CM 단일쿼리+필터: DB={}건/{}ms → 필터후={}건 (empCodes={})",
                all.size(), queryTime, merged.size(), empCodes.size());
        return new ArrayList<>(merged.values());
    }

    /**
<<<<<<< HEAD
     * ContractMaster 수금+모집 사원코드 합집합 조회 — OR 1번 쿼리로 라운드트립 절반
     * 필터가 적은 넓은 쿼리(업적총괄/보험사별현황)용: base 조건만으로는 결과가 너무 많음
     * CM_CHUNK_SIZE=500: (수금 IN 500) OR (모집 IN 500) = 1000 파라미터 (MSSQL 2100 안전)
=======
     * ContractMaster 수금+모집 사원코드 합집합 조회 — 청크 IN 방식
     * 업적총괄/보험사별현황용
     * CM_CHUNK_SIZE=500: MSSQL 인덱스 시크 유도
>>>>>>> 3d4af7c348df7920d2b6c4bab0bf46ab6ebbe48e
     */
    private List<ContractMaster> searchCmByBothEmpCodesChunked(BooleanBuilder base, Set<String> empCodes) {
        List<String> codeList = new ArrayList<>(empCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        long start = System.currentTimeMillis();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CM_CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CM_CHUNK_SIZE, codeList.size()));
            // OR 1번 쿼리: (수금사원코드 IN chunk) OR (모집사원코드 IN chunk)
            BooleanExpression orgCondition = contractMaster.collectionEmployeeCode.in(chunk)
                    .or(contractMaster.recruitEmployeeCode.in(chunk));
            queryFactory.selectFrom(contractMaster)
<<<<<<< HEAD
                    .where(new BooleanBuilder(base).and(orgCondition))
=======
                    .where(new BooleanBuilder(base).and(contractMaster.collectionEmployeeCode.in(chunk)))
                    .fetch()
                    .forEach(cm -> merged.putIfAbsent(cmKey(cm), cm));
            chunkCount++;
        }
        for (int i = 0; i < codeList.size(); i += CM_CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CM_CHUNK_SIZE, codeList.size()));
            queryFactory.selectFrom(contractMaster)
                    .where(new BooleanBuilder(base).and(contractMaster.recruitEmployeeCode.in(chunk)))
>>>>>>> 3d4af7c348df7920d2b6c4bab0bf46ab6ebbe48e
                    .fetch()
                    .forEach(cm -> merged.putIfAbsent(cmKey(cm), cm));
            chunkCount++;
        }

        log.info("[PERF-Stats] CM 청크IN(OR): {}건, {}ms (empCodes={}, {}청크)",
                merged.size(), System.currentTimeMillis() - start, empCodes.size(), chunkCount);
        return new ArrayList<>(merged.values());
    }

    /**
     * ContractMasterGa 수금+모집 사원코드 합집합 조회 — 단일 쿼리 + Java 필터
     * GA 테이블은 소형 → 1회 쿼리가 청크보다 빠름
     * composite key (보험사코드|증권번호|계약코드) 기준 중복 제거
     */
    private List<ContractMasterGa> searchGaByBothEmpCodes(BooleanBuilder base, Set<String> empCodes) {
        long start = System.currentTimeMillis();

        List<ContractMasterGa> all = queryFactory.selectFrom(contractMasterGa).where(base).fetch();
        long queryTime = System.currentTimeMillis() - start;

        LinkedHashMap<String, ContractMasterGa> merged = new LinkedHashMap<>();
        for (ContractMasterGa ga : all) {
            String collEmp = ga.getCollectionEmployeeCode();
            String recEmp = ga.getRecruitEmployeeCode();
            if ((collEmp != null && empCodes.contains(collEmp)) ||
                    (recEmp != null && empCodes.contains(recEmp))) {
                merged.putIfAbsent(gaKey(ga), ga);
            }
        }

        log.info("[PERF-Stats] GA 단일쿼리+필터: DB={}건/{}ms → 필터후={}건 (empCodes={})",
                all.size(), queryTime, merged.size(), empCodes.size());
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

    /** CDE 보험사유형 필터: "생보"=ISR1%, "손보"=ISR2% */
    private static BooleanExpression cdeInsurerType(String insurerType) {
        if (insurerType == null || insurerType.isBlank()) return null;
        if ("생보".equals(insurerType)) return commissionDetailEmployee.partnerCompany.startsWith("ISR1");
        if ("손보".equals(insurerType)) return commissionDetailEmployee.partnerCompany.startsWith("ISR2");
        return null;
    }

    /** CDE 납입방법 = */
    private static BooleanExpression cdePaymentMethodEq(String val) {
        return val != null && !val.isBlank() ? commissionDetailEmployee.paymentMethod.eq(val) : null;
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

    // ========== ContractMaster 추가 필터 조건 ==========

    /** CM 보험사유형 필터: "생보"=ISR1%, "손보"=ISR2% */
    private static BooleanExpression cmInsurerType(String insurerType) {
        if (insurerType == null || insurerType.isBlank()) return null;
        if ("생보".equals(insurerType)) return contractMaster.insuranceCompanyCode.startsWith("ISR1");
        if ("손보".equals(insurerType)) return contractMaster.insuranceCompanyCode.startsWith("ISR2");
        return null;
    }

    /** CM 계약상태 = */
    private static BooleanExpression cmContractStatusEq(String val) {
        return val != null && !val.isBlank() ? contractMaster.contractStatus.eq(val) : null;
    }

    /** CM 계약구분(상품구분) = */
    private static BooleanExpression cmContractTypeEq(String val) {
        return val != null && !val.isBlank() ? contractMaster.contractType.eq(val) : null;
    }

    /** CM 납입주기 = */
    private static BooleanExpression cmPaymentCycleEq(String val) {
        return val != null && !val.isBlank() ? contractMaster.paymentCycle.eq(val) : null;
    }

    /** CM 사원코드 = (수금 OR 모집) */
    private static BooleanExpression cmEmployeeCodeEq(String val) {
        if (val == null || val.isBlank()) return null;
        return contractMaster.collectionEmployeeCode.eq(val)
                .or(contractMaster.recruitEmployeeCode.eq(val));
    }
}
