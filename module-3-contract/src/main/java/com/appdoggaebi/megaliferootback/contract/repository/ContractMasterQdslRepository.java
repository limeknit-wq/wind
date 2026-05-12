package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.NumberPath;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.Optional;
import org.springframework.transaction.annotation.Transactional;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;

/**
 * 계약마스터 QueryDSL Repository
 * — Specification 기반 쿼리를 QueryDSL로 대체
 * — MSSQL 2100 파라미터 제한 대응: 청크 분할 (searchAll=500, searchNewContractClosing=2000)
 * — composite key 중복 제거: insuranceCompanyCode + "|" + policyNumber
 */
@Slf4j
@Repository
public class ContractMasterQdslRepository {

    /** 계약마스터 대형 테이블 → 500청크가 MSSQL 옵티마이저에 유리 (인덱스 시크 유도) */
    private static final int CHUNK_SIZE = 500;
    /** 신계약마감: 소형 결과셋 → 2000청크로 라운드트립 최소화 */
    private static final int CHUNK_SIZE_CLOSING = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public ContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== 1. searchAll (계약현황 메인) ========================

    /**
     * 계약마스터 목록 조회 (다중 필터) — ContractService.searchContractsAll() 대체
     *
     * @param orgEmployeeCodes null=조직필터 없음(전체), empty=결과없음, non-empty=청크 분할
     * @param managementMode "1"=수금사원, "2"=모집사원, else=양쪽 OR
     */
    public List<ContractMaster> searchAll(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String collectionStatus, String contractTransferType,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String managementMode, Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder baseWhere = new BooleanBuilder();
        baseWhere.and(eqIfPresent(contractMaster.insuranceCompanyCode, insuranceCompanyCode));
        baseWhere.and(eqIfPresent(contractMaster.policyNumber, policyNumber));
        baseWhere.and(contractDateFrom(contractDateFrom));
        baseWhere.and(contractDateTo(contractDateTo));
        baseWhere.and(eqIfPresent(contractMaster.contractStatus, contractStatus));
        baseWhere.and(likeIfPresent(contractMaster.contractorName, contractorName));
        baseWhere.and(likeIfPresent(contractMaster.insuredName, insuredName));
        baseWhere.and(eqIfPresent(contractMaster.recruitEmployeeCode, recruitEmployeeCode));
        baseWhere.and(eqIfPresent(contractMaster.collectionEmployeeCode, collectionEmployeeCode));
        baseWhere.and(contractTypeEq(contractType));
        baseWhere.and(insuranceTypeCodeFilter(insuranceTypeCode));
        baseWhere.and(eqIfPresent(contractMaster.productGroup, productGroup));
        baseWhere.and(collectionStatusEq(collectionStatus));
        baseWhere.and(contractTransferTypeEq(contractTransferType));
        baseWhere.and(lastPaymentMonthBetween(lastPaymentMonthFrom, lastPaymentMonthTo));

        // 조직필터 없음 → 단일 쿼리
        if (orgEmployeeCodes == null) {
            List<ContractMaster> result = queryFactory
                    .selectFrom(contractMaster)
                    .where(baseWhere)
                    .fetch();
            log.info("[PERF-CM-QDsl] searchAll 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // 조직필터 비어있음 → 빈 결과
        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한 대응)
        return executeChunkedOrgFilter(baseWhere, orgEmployeeCodes, managementMode, CHUNK_SIZE, t0, "searchAll");
    }

    // ======================== 2. searchNewContractClosing (신계약마감) ========================

    /**
     * 신계약마감 조회 — ContractClosingService.searchNewContractClosingAll() 대체
     * - contractStatus 미적용 (MegaNet SP는 계약상태 무관 조회)
     * - productGroup, collectionStatus, contractTransferType, lastPaymentMonth 미사용
     * - 2000 청크 사이즈
     */
    public List<ContractMaster> searchNewContractClosing(
            String insuranceCompanyCode,
            String contractDateFrom, String contractDateTo,
            String collectionStatus,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode,
            String policyNumber, String contractorName, String insuredName,
            String managementMode, Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder baseWhere = new BooleanBuilder();
        baseWhere.and(eqIfPresent(contractMaster.insuranceCompanyCode, insuranceCompanyCode));
        baseWhere.and(contractDateFrom(contractDateFrom));
        baseWhere.and(contractDateTo(contractDateTo));
        baseWhere.and(collectionStatusEq(collectionStatus));
        baseWhere.and(eqIfPresent(contractMaster.recruitEmployeeCode, recruitEmployeeCode));
        baseWhere.and(eqIfPresent(contractMaster.collectionEmployeeCode, collectionEmployeeCode));
        baseWhere.and(contractTypeEq(contractType));
        baseWhere.and(insuranceTypeCodeFilter(insuranceTypeCode));
        baseWhere.and(eqIfPresent(contractMaster.policyNumber, policyNumber));
        baseWhere.and(likeIfPresent(contractMaster.contractorName, contractorName));
        baseWhere.and(likeIfPresent(contractMaster.insuredName, insuredName));

        // 조직필터 없음
        if (orgEmployeeCodes == null) {
            List<ContractMaster> result = queryFactory
                    .selectFrom(contractMaster)
                    .where(baseWhere)
                    .fetch();
            log.info("[PERF-CM-QDsl] searchNewContractClosing 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        return executeChunkedOrgFilter(baseWhere, orgEmployeeCodes, managementMode, CHUNK_SIZE_CLOSING, t0, "searchNewContractClosing");
    }

    // ======================== 3. searchOverdueLapsed (미유지-연체,실효) ========================

    /**
     * 미유지(연체,실효) 조회 — ContractService.searchOverdueLapsedResponse() 대체
     * - 수금사원코드만 사용 (모집사원코드 미사용)
     * - contractDateMonthBetween: YYYYMM → YYYYMM01~YYYYMM31
     * - VIEW 조건 pushdown: 계약상태=C01, 계약구분 NOT IN (자동차,일반), 납입주기=월납,
     *   계약상세상태 제외 목록 → SQL 레벨에서 필터하여 결과셋 대폭 감소
     * - 2000 청크 사이즈 (VIEW 조건 pushdown으로 결과셋 축소됨)
     */
    public List<ContractMaster> searchOverdueLapsed(
            String insuranceCompanyCode, String insuranceTypeCode,
            String policyNumber,
            String contractMonthFrom, String contractMonthTo,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String contractorName, String insuredName,
            String employeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder baseWhere = new BooleanBuilder();
        baseWhere.and(eqIfPresent(contractMaster.insuranceCompanyCode, insuranceCompanyCode));
        baseWhere.and(insuranceTypeCodeFilter(insuranceTypeCode));
        baseWhere.and(eqIfPresent(contractMaster.policyNumber, policyNumber));
        baseWhere.and(contractDateMonthBetween(contractMonthFrom, contractMonthTo));
        baseWhere.and(lastPaymentMonthBetween(lastPaymentMonthFrom, lastPaymentMonthTo));
        baseWhere.and(likeIfPresent(contractMaster.contractorName, contractorName));
        baseWhere.and(likeIfPresent(contractMaster.insuredName, insuredName));
        baseWhere.and(eqIfPresent(contractMaster.recruitEmployeeCode, employeeCode));

        // VIEW 조건 pushdown (계약마스터_통계_미유지V) — computeCollectionStatus()에서 ""반환하는 건을 SQL에서 사전 제외
        // C07/C06/C08(실효)도 포함해야 하므로 C01 OR C07/C06/C08
        baseWhere.and(contractMaster.contractStatus.in("C01", "C06", "C07", "C08"));
        baseWhere.and(contractMaster.contractType.isNull()
                .or(contractMaster.contractType.notIn("자동차", "일반")));
        baseWhere.and(contractMaster.paymentCycle.eq("월납"));
        baseWhere.and(contractMaster.contractDetailStatus.isNull()
                .or(contractMaster.contractDetailStatus.notIn(
                        "05", "07", "08", "09", "10", "11", "14", "16", "17", "18", "19", "20", "21", "22")));
        // lastPaymentMonth must be valid (non-null, non-empty) OR contractDate must exist (fallback in computeCollectionStatus)
        baseWhere.and(
                contractMaster.lastPaymentMonth.isNotNull().and(contractMaster.lastPaymentMonth.ne(""))
                .or(contractMaster.contractDate.isNotNull().and(contractMaster.contractDate.ne("")))
        );

        // 조직필터 없음
        if (orgEmployeeCodes == null) {
            List<ContractMaster> result = queryFactory
                    .selectFrom(contractMaster)
                    .where(baseWhere)
                    .fetch();
            log.info("[PERF-CM-QDsl] searchOverdueLapsed 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // 미유지: 수금사원코드만 사용 (모집사원코드 미사용)
        // VIEW 조건 pushdown으로 결과셋 대폭 감소 → 2000 청크 사용 (라운드트립 최소화)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE_CLOSING) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE_CLOSING, codeList.size()));
            long ct0 = System.currentTimeMillis();
            queryFactory.selectFrom(contractMaster)
                    .where(baseWhere, contractMaster.collectionEmployeeCode.in(chunk))
                    .fetch()
                    .forEach(c -> {
                        String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                        merged.putIfAbsent(key, c);
                    });
            chunkCount++;
            log.info("[PERF-CM-QDsl] searchOverdueLapsed chunk#{} {}건: {}ms",
                    chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-CM-QDsl] searchOverdueLapsed 전체: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    // ======================== 공통: 청크 분할 + managementMode 분기 ========================

    /**
     * managementMode에 따라 IN절 청크 분할 실행
     * - "1": 수금사원코드 IN
     * - "2": 모집사원코드 IN
     * - else: 양쪽 각각 쿼리 후 합집합 (composite key 중복제거)
     */
    private List<ContractMaster> executeChunkedOrgFilter(
            BooleanBuilder baseWhere, Set<String> orgEmployeeCodes,
            String managementMode, int chunkSize, long t0, String methodName) {

        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        // Hibernate persistence context 클리어 + read-only 모드 → dirty-checking/스냅샷 오버헤드 제거
        em.clear();
        org.hibernate.Session session = em.unwrap(org.hibernate.Session.class);
        session.setDefaultReadOnly(true);

        if ("2".equals(managementMode)) {
            // 모집사원코드만
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMaster)
                        .where(baseWhere, contractMaster.recruitEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> {
                            String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                            merged.putIfAbsent(key, c);
                        });
                chunkCount++;
                log.info("[PERF-CM-QDsl] {} recruit chunk#{} {}건: {}ms",
                        methodName, chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        } else if ("1".equals(managementMode)) {
            // 수금사원코드만
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMaster)
                        .where(baseWhere, contractMaster.collectionEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> {
                            String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                            merged.putIfAbsent(key, c);
                        });
                chunkCount++;
                log.info("[PERF-CM-QDsl] {} collection chunk#{} {}건: {}ms",
                        methodName, chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        } else {
            // 양쪽 OR: 모집 + 수금 각각 청크 분할 후 합집합
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMaster)
                        .where(baseWhere, contractMaster.recruitEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> {
                            String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                            merged.putIfAbsent(key, c);
                        });
                chunkCount++;
                log.info("[PERF-CM-QDsl] {} recruit(OR) chunk#{} {}건: {}ms",
                        methodName, chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMaster)
                        .where(baseWhere, contractMaster.collectionEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> {
                            String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                            merged.putIfAbsent(key, c);
                        });
                chunkCount++;
                log.info("[PERF-CM-QDsl] {} collection(OR) chunk#{} {}건: {}ms",
                        methodName, chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        }

        log.info("[PERF-CM-QDsl] {} 전체: {}ms, {}청크, {}건, mode={}",
                methodName, System.currentTimeMillis() - t0, chunkCount, merged.size(), managementMode);
        return new ArrayList<>(merged.values());
    }

    // ======================== 정적 헬퍼 (BooleanExpression) ========================

    /** 값이 있으면 eq, 없으면 null (무시) */
    private static BooleanExpression eqIfPresent(StringPath path, String value) {
        return StringUtils.hasText(value) ? path.eq(value) : null;
    }

    /** 값이 있으면 LIKE %value%, 없으면 null */
    private static BooleanExpression likeIfPresent(StringPath path, String value) {
        return StringUtils.hasText(value) ? path.contains(value) : null;
    }

    /** 계약일자 >= (하이픈 제거) */
    private static BooleanExpression contractDateFrom(String from) {
        if (!StringUtils.hasText(from)) return null;
        String norm = from.replace("-", "");
        return contractMaster.contractDate.goe(norm);
    }

    /** 계약일자 <= (하이픈 제거) */
    private static BooleanExpression contractDateTo(String to) {
        if (!StringUtils.hasText(to)) return null;
        String norm = to.replace("-", "");
        return contractMaster.contractDate.loe(norm);
    }

    /**
     * 계약구분 eq + OR isNull (MegaNet 패턴: 장기 조회 시 NULL 포함)
     */
    private static BooleanExpression contractTypeEq(String contractType) {
        if (!StringUtils.hasText(contractType)) return null;
        return contractMaster.contractType.eq(contractType)
                .or(contractMaster.contractType.isNull());
    }

    /**
     * 생손보구분 필터: "life"→'생%', "nonlife"→'손%', else→eq
     */
    private static BooleanExpression insuranceTypeCodeFilter(String insuranceTypeCode) {
        if (!StringUtils.hasText(insuranceTypeCode)) return null;
        if ("life".equals(insuranceTypeCode)) {
            return contractMaster.insuranceTypeCode.startsWith("생");
        } else if ("nonlife".equals(insuranceTypeCode)) {
            return contractMaster.insuranceTypeCode.startsWith("손");
        }
        return contractMaster.insuranceTypeCode.eq(insuranceTypeCode);
    }

    /**
     * 수금상태: "정상"→(isNull OR "" OR "정상"), else→eq
     * 엔티티 필드명: Status (대문자 S)
     */
    private static BooleanExpression collectionStatusEq(String collectionStatus) {
        if (!StringUtils.hasText(collectionStatus)) return null;
        if ("정상".equals(collectionStatus)) {
            return contractMaster.Status.isNull()
                    .or(contractMaster.Status.eq(""))
                    .or(contractMaster.Status.eq("정상"));
        }
        return contractMaster.Status.eq(collectionStatus);
    }

    /**
     * 계약이관구분: "00"→(isNull OR ""), else→eq
     */
    private static BooleanExpression contractTransferTypeEq(String contractTransferType) {
        if (!StringUtils.hasText(contractTransferType)) return null;
        if ("00".equals(contractTransferType)) {
            return contractMaster.contractTransferType.isNull()
                    .or(contractMaster.contractTransferType.eq(""));
        }
        return contractMaster.contractTransferType.eq(contractTransferType);
    }

    /**
     * 최종납입월도 BETWEEN (하이픈 제거)
     */
    private static BooleanExpression lastPaymentMonthBetween(String from, String to) {
        String normFrom = from != null ? from.replace("-", "") : null;
        String normTo = to != null ? to.replace("-", "") : null;
        if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
            return contractMaster.lastPaymentMonth.between(normFrom, normTo);
        } else if (StringUtils.hasText(normFrom)) {
            return contractMaster.lastPaymentMonth.goe(normFrom);
        } else if (StringUtils.hasText(normTo)) {
            return contractMaster.lastPaymentMonth.loe(normTo);
        }
        return null;
    }

    /**
     * 계약일자의 YYYYMM 범위 필터 (미유지 화면용)
     * YYYYMM → YYYYMM01~YYYYMM31 (인덱스 활용 가능하도록 날짜 범위 변환)
     */
    private static BooleanExpression contractDateMonthBetween(String monthFrom, String monthTo) {
        String normFrom = monthFrom != null ? monthFrom.replace("-", "") : null;
        String normTo = monthTo != null ? monthTo.replace("-", "") : null;
        if (normFrom != null && normFrom.length() > 6) normFrom = normFrom.substring(0, 6);
        if (normTo != null && normTo.length() > 6) normTo = normTo.substring(0, 6);

        if (!StringUtils.hasText(normFrom) && !StringUtils.hasText(normTo)) return null;

        String dateFrom = StringUtils.hasText(normFrom) ? normFrom + "01" : null;
        String dateTo = StringUtils.hasText(normTo) ? normTo + "31" : null;

        if (dateFrom != null && dateTo != null) {
            return contractMaster.contractDate.between(dateFrom, dateTo);
        } else if (dateFrom != null) {
            return contractMaster.contractDate.goe(dateFrom);
        } else {
            return contractMaster.contractDate.loe(dateTo);
        }
    }

    // ======================== 단건 조회 / 저장 / Native Query ========================

    /** 단건 조회 (composite key) */
    public Optional<ContractMaster> findById(ContractMaster.Id id) {
        ContractMaster found = em.find(ContractMaster.class, id);
        return Optional.ofNullable(found);
    }

    /** 보험사코드 + 증권번호 목록 배치 조회 (N+1 방지) */
    public List<ContractMaster> findByInsuranceCompanyCodeAndPolicyNumberIn(String insuranceCompanyCode, List<String> policyNumbers) {
        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyList();
        return queryFactory.selectFrom(contractMaster)
                .where(contractMaster.insuranceCompanyCode.eq(insuranceCompanyCode),
                       contractMaster.policyNumber.in(policyNumbers))
                .fetch();
    }

    /** 저장 (insert or update) */
    @Transactional
    public ContractMaster save(ContractMaster entity) {
        return em.merge(entity);
    }

    /** 보험사명 조회 (증번관리 테이블) */
    @SuppressWarnings("unchecked")
    public List<Object[]> findDistinctInsuranceCompanyNames() {
        return em.createNativeQuery(
            "SELECT DISTINCT 보험사코드, 보험사명 FROM 증번관리 WHERE 보험사코드 IS NOT NULL AND 보험사명 IS NOT NULL"
        ).getResultList();
    }

    /** 보험사명 조회 (증번관리2 테이블) */
    @SuppressWarnings("unchecked")
    public List<Object[]> findDistinctInsuranceCompanyNames2() {
        return em.createNativeQuery(
            "SELECT DISTINCT 보험사코드, 보험사명 FROM 증번관리2 WHERE 보험사코드 IS NOT NULL AND 보험사명 IS NOT NULL"
        ).getResultList();
    }

    /**
     * 최종납입회차 BETWEEN (String→Long 파싱)
     */
    private static BooleanExpression lastPaymentInstallmentBetween(String from, String to) {
        Long longFrom = StringUtils.hasText(from) ? Long.parseLong(from) : null;
        Long longTo = StringUtils.hasText(to) ? Long.parseLong(to) : null;
        if (longFrom != null && longTo != null) {
            return contractMaster.lastPaymentInstallment.between(longFrom, longTo);
        } else if (longFrom != null) {
            return contractMaster.lastPaymentInstallment.goe(longFrom);
        } else if (longTo != null) {
            return contractMaster.lastPaymentInstallment.loe(longTo);
        }
        return null;
    }
}
