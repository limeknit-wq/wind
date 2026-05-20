package com.appdoggaebi.megaliferootback.stats.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.Expressions;
import com.querydsl.core.types.dsl.StringExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;
import java.util.stream.Collectors;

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
    /** 계약마스터 대형 테이블 — 라운드트립 최소화 (500일 때 더 느림 확인) */
    private static final int CM_CHUNK_SIZE = 2000;
    private static final List<String> RANKING_PAYMENT_CYCLES = List.of("월납", "6월납", "연납", "년납");
    private static final List<String> EXCLUDED_STATUSES = List.of("C02", "C04", "C09", "C11");

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StatsQueryRepository(EntityManager em) {
        this.em = em;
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

        // YYYYMM → YYYYMMDD 패딩 + between 직접 비교 → 복합 인덱스 활용
        String cleanFrom = padDateFrom(dateFrom);
        String cleanTo = padDateTo(dateTo);

        BooleanBuilder base = new BooleanBuilder()
                .and(cmInsurerEq(insurerCode));
        if (cleanFrom != null && cleanTo != null) {
            base.and(contractMaster.contractDate.between(cleanFrom, cleanTo));
        } else if (cleanFrom != null) {
            base.and(contractMaster.contractDate.goe(cleanFrom));
        } else if (cleanTo != null) {
            base.and(contractMaster.contractDate.loe(cleanTo));
        }

        // empCodes가 null이면 사원 필터 없이 전체 조회
        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }
        if (empCodes.isEmpty()) return Collections.emptyList();
        return searchCmByBothEmpCodesChunked(base, empCodes);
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

        String cleanFrom = padDateFrom(dateFrom);
        String cleanTo = padDateTo(dateTo);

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

        // empCodes가 null이면 사원 필터 없이 전체 조회
        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }
        if (empCodes.isEmpty()) return Collections.emptyList();
        return searchCmByBothEmpCodesChunked(base, empCodes);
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
                .and(contractMaster.contractDate.between(padDateFrom(dateFrom), padDateTo(dateTo)))
                .and(contractMaster.paymentCycle.in(RANKING_PAYMENT_CYCLES))
                .and(cmInsurerEq(insurerCode));

        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }
        return searchCmByBothEmpCodesChunked(base, empCodes);
    }

    /**
     * 영업일보/보험사별실적순위/부문별업적순위용 계약마스터 조회 — 확장 필터
     */
    public List<ContractMaster> findContractsForRanking(
            Set<String> empCodes, String dateFrom, String dateTo, boolean isCurrent,
            String insurerCode, String insurerType, String productType) {

        BooleanBuilder base = new BooleanBuilder()
                .and(contractMaster.contractDate.between(padDateFrom(dateFrom), padDateTo(dateTo)))
                .and(contractMaster.paymentCycle.in(RANKING_PAYMENT_CYCLES))
                .and(cmStatusFilter(isCurrent))
                .and(cmInsurerEq(insurerCode))
                .and(cmInsurerType(insurerType))
                .and(cmContractTypeEq(productType));

        if (empCodes == null) {
            return queryFactory.selectFrom(contractMaster).where(base).fetch();
        }

        return searchCmByBothEmpCodesChunked(base, empCodes);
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
                .and(contractMasterGa.contractDate.between(padDateFrom(dateFrom), padDateTo(dateTo)))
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
                    .where(new BooleanBuilder(base).and(buildLiteralIn(commissionDetailEmployee.employeeCode, chunk)))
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
                    .where(new BooleanBuilder(base).and(buildLiteralIn(commissionDetailEmployee.employeeCode, chunk)))
                    .fetch());
        }

        log.info("[PERF-Stats] findCommissionDetails(ext): {}건, {}ms (month={}, empCodes={}, isr={}, date={}-{}, insurerType={}, paymentMethod={})",
                result.size(), System.currentTimeMillis() - start,
                performanceMonth, empCodes.size(), partnerCompany,
                contractDateFrom, contractDateTo, insurerType, paymentMethod);
        return result;
    }

    /**
     * 영업일보 집계 조회 — DB-level GROUP BY로 contractDate별 건수/보험료 집계
     * 268K 엔티티 로드 대신 ~31행(일별) 반환 → 600x 성능 개선
     *
     * @return List of [contractDate(String), distinctPolicyCount(Long), totalPaidPremium(Long)]
     */
    public List<Object[]> findDailyReportAggregated(
            String performanceMonth, Set<String> empCodes, String partnerCompany,
            String contractDateFrom, String contractDateTo,
            String insurerType) {

        BooleanBuilder base = new BooleanBuilder()
                .and(commissionDetailEmployee.performanceMonth.eq(performanceMonth))
                .and(commissionDetailEmployee.commissionType.eq("FC"))
                .and(cdePartnerEq(partnerCompany))
                .and(cdeDateGoe(contractDateFrom))
                .and(cdeDateLoe(contractDateTo))
                .and(cdeInsurerType(insurerType));

        long start = System.currentTimeMillis();

        if (empCodes == null) {
            // 전체 조직 (root) — 단일 GROUP BY 쿼리 (커버링 인덱스 활용)
            // 증권번호는 보험사 간 고유 → COUNT(DISTINCT 증권번호) = COUNT(DISTINCT 제휴사|증권번호)
            List<Tuple> tuples = queryFactory
                    .select(commissionDetailEmployee.contractDate,
                            commissionDetailEmployee.policyNumber.countDistinct(),
                            commissionDetailEmployee.paidPremium.sum())
                    .from(commissionDetailEmployee)
                    .where(base)
                    .groupBy(commissionDetailEmployee.contractDate)
                    .orderBy(commissionDetailEmployee.contractDate.asc())
                    .fetch();

            List<Object[]> result = new ArrayList<>(tuples.size());
            for (Tuple t : tuples) {
                result.add(new Object[]{
                        t.get(commissionDetailEmployee.contractDate),
                        t.get(commissionDetailEmployee.policyNumber.countDistinct()),
                        t.get(commissionDetailEmployee.paidPremium.sum())
                });
            }
            log.info("[PERF-Stats] findDailyReportAggregated(전체): {}행, {}ms",
                    result.size(), System.currentTimeMillis() - start);
            return result;
        }

        if (empCodes.isEmpty()) return Collections.emptyList();

        // 특정 조직 — 청크별 Tuple projection + Java 머지
        // COUNT(DISTINCT)는 청크 간 중복 가능 → 가벼운 Tuple로 수집 후 Java에서 집계
        List<String> codeList = new ArrayList<>(empCodes);
        // dateKey → Set<compositeKey> (중복 제거용)
        Map<String, Set<String>> dateToKeys = new LinkedHashMap<>();
        // dateKey → sum(paidPremium)
        Map<String, Long> dateToSum = new LinkedHashMap<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            List<Tuple> tuples = queryFactory
                    .select(commissionDetailEmployee.contractDate,
                            commissionDetailEmployee.partnerCompany,
                            commissionDetailEmployee.policyNumber,
                            commissionDetailEmployee.paidPremium)
                    .from(commissionDetailEmployee)
                    .where(new BooleanBuilder(base).and(buildLiteralIn(commissionDetailEmployee.employeeCode, chunk)))
                    .fetch();

            for (Tuple t : tuples) {
                String date = t.get(commissionDetailEmployee.contractDate);
                if (date == null) date = "";
                String partner = t.get(commissionDetailEmployee.partnerCompany);
                String policy = t.get(commissionDetailEmployee.policyNumber);
                Long paid = t.get(commissionDetailEmployee.paidPremium);

                String key = (partner != null ? partner : "") + "|" + (policy != null ? policy : "");
                dateToKeys.computeIfAbsent(date, k -> new HashSet<>()).add(key);
                dateToSum.merge(date, paid != null ? paid : 0L, Long::sum);
            }
        }

        List<Object[]> result = new ArrayList<>(dateToKeys.size());
        dateToKeys.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .forEach(e -> result.add(new Object[]{
                        e.getKey(),
                        (long) e.getValue().size(),
                        dateToSum.getOrDefault(e.getKey(), 0L)
                }));

        log.info("[PERF-Stats] findDailyReportAggregated(조직): {}행, {}ms (empCodes={})",
                result.size(), System.currentTimeMillis() - start, empCodes.size());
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
                            buildLiteralIn(syClosingEmployeeMaster.directStoreCode, chunk))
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
                            buildLiteralIn(syClosingEmployeeMaster.employeeCode, chunk))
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
                    .where(buildLiteralIn(employee.employeeCode, chunk))
                    .fetch()
                    .forEach(e -> result.putIfAbsent(e.getEmployeeCode(), e));
        }

        log.info("[PERF-Stats] findEmployeesByCode: {}건, {}ms (codes={})",
                result.size(), System.currentTimeMillis() - start, employeeCodes.size());
        return result;
    }

    // ========== 수금+모집 합집합 청크 조회 (공통 패턴) ==========

    /**
     * ContractMaster 수금+모집 사원코드 합집합 조회 — OR 기반 단일 쿼리
     * (collectionEmployeeCode IN chunk OR recruitEmployeeCode IN chunk) → 라운드트립 절반
     * MSSQL literal IN 사용 → parameterized 대비 100x 빠름
     * empCodes는 캐시에서 온 시스템 생성 알파벳+숫자 코드 → SQL injection 위험 없음
     */
    private List<ContractMaster> searchCmByBothEmpCodesChunked(BooleanBuilder base, Set<String> empCodes) {
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        long start = System.currentTimeMillis();

        List<String> codeList = new ArrayList<>(empCodes);
        int chunkCount = 0;

        // OR 기반 단일 루프: (수금 IN chunk OR 모집 IN chunk) → 2×N → 1×N 라운드트립
        for (int i = 0; i < codeList.size(); i += CM_CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CM_CHUNK_SIZE, codeList.size()));
            BooleanExpression collIn = buildLiteralIn(contractMaster.collectionEmployeeCode, chunk);
            BooleanExpression recIn = buildLiteralIn(contractMaster.recruitEmployeeCode, chunk);
            queryFactory.selectFrom(contractMaster)
                    .where(new BooleanBuilder(base).and(collIn.or(recIn)))
                    .fetch()
                    .forEach(cm -> merged.putIfAbsent(cmKey(cm), cm));
            chunkCount++;
            em.clear();
        }

        log.info("[PERF-Stats] CM 프로젝션 수금|모집 OR 리터럴IN: {}건/{}ms (empCodes={}, {}청크)",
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

    // ========== 날짜 유틸 ==========

    /** YYYYMM → YYYYMMDD 패딩 (from은 01, to는 31 사용) */
    private static String padDateFrom(String date) {
        if (date == null) return null;
        String clean = date.replace("-", "");
        return clean.length() == 6 ? clean + "01" : clean;
    }

    private static String padDateTo(String date) {
        if (date == null) return null;
        String clean = date.replace("-", "");
        return clean.length() == 6 ? clean + "31" : clean;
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

    /** CDE 계약일자 >= (DB 데이터가 YYYYMMDD 고정이므로 직접 비교 — 인덱스 사용 가능) */
    private static BooleanExpression cdeDateGoe(String date) {
        if (date == null || date.isBlank()) return null;
        return commissionDetailEmployee.contractDate.goe(date.replace("-", ""));
    }

    /** CDE 계약일자 <= (DB 데이터가 YYYYMMDD 고정이므로 직접 비교 — 인덱스 사용 가능) */
    private static BooleanExpression cdeDateLoe(String date) {
        if (date == null || date.isBlank()) return null;
        return commissionDetailEmployee.contractDate.loe(date.replace("-", ""));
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

    // ========== Literal IN절 헬퍼 (MSSQL parameterized IN 100x 성능 문제 해결) ==========

    /**
     * QueryDSL literal IN절 생성 — MSSQL 파라미터 바인딩 우회
     * Parameterized: WHERE col IN (?,?,?...) → 2000개 ? → 56s (MSSQL 옵티마이저 실패)
     * Literal:       WHERE col IN ('M4001','M4002'...) → 0.5s (100x 빠름)
     *
     * empCodes는 ClosingDataCacheService에서 생성한 알파벳+숫자 사원코드 → SQL injection 위험 없음
     * 안전 검증: [A-Za-z0-9_] 패턴만 허용, 위반 시 즉시 예외
     */
    private static BooleanExpression buildLiteralIn(StringPath column, List<String> values) {
        if (values == null || values.isEmpty()) return Expressions.FALSE;
        String inClause = values.stream()
                .peek(StatsQueryRepository::validateEmpCode)
                .map(v -> "'" + v + "'")
                .collect(Collectors.joining(","));
        return Expressions.booleanTemplate("{0} IN (" + inClause + ")", column);
    }

    /** 사원코드/점포코드 안전 검증 — 알파벳+숫자+밑줄만 허용 (regex 회피, O(n) 문자 검사) */
    private static void validateEmpCode(String code) {
        if (code == null || code.isEmpty()) {
            throw new IllegalArgumentException("Null or empty code for literal IN");
        }
        for (int i = 0; i < code.length(); i++) {
            char c = code.charAt(i);
            if (!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
                    (c >= '0' && c <= '9') || c == '_')) {
                throw new IllegalArgumentException("Invalid code for literal IN: " + code);
            }
        }
    }
}
