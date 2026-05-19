package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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
 * — 단일 search() 메서드 + public static BooleanExpression 헬퍼
 * — MSSQL 2100 파라미터 제한 대응: 청크 분할
 * — composite key 중복 제거: insuranceCompanyCode + "|" + policyNumber
 */
@Slf4j
@Repository
public class ContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public ContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== 단일 search 메서드 ========================

    /**
     * 계약마스터 목록 조회 (통합) — 호출자가 BooleanBuilder로 조건을 조립하여 전달.
     *
     * @param baseConditions  QueryDSL WHERE 조건 (호출자가 조립)
     * @param orgEmployeeCodes null=조직필터 없음(전체), empty=결과없음, non-empty=청크 분할
     * @param managementMode "1"=수금사원, "2"=모집사원, else=양쪽 OR
     * @param chunkSize       IN절 청크 크기 (500: 대형 테이블, 2000: 소형 결과셋)
     */
    public List<ContractMaster> search(
            BooleanBuilder baseConditions,
            Set<String> orgEmployeeCodes,
            String managementMode,
            int chunkSize) {

        long t0 = System.currentTimeMillis();

        // 조직필터 없음 -> 단일 쿼리
        if (orgEmployeeCodes == null) {
            List<ContractMaster> result = queryFactory
                    .selectFrom(contractMaster)
                    .where(baseConditions)
                    .fetch();
            log.info("[PERF-CM-QDsl] search 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // 조직필터 비어있음 -> 빈 결과
        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한 대응)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        // Hibernate persistence context clear + read-only mode
        em.clear();
        org.hibernate.Session session = em.unwrap(org.hibernate.Session.class);
        session.setDefaultReadOnly(true);

        // OR 모드: 수금+모집 양쪽 IN을 1개 쿼리로 합침 → MSSQL 파라미터 2배이므로 청크 절반
        int effectiveChunkSize = ("1".equals(managementMode) || "2".equals(managementMode))
                ? chunkSize : Math.min(chunkSize, 1000);

        for (int i = 0; i < codeList.size(); i += effectiveChunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + effectiveChunkSize, codeList.size()));
            long ct0 = System.currentTimeMillis();

            BooleanExpression orgCondition;
            if ("2".equals(managementMode)) {
                orgCondition = contractMaster.recruitEmployeeCode.in(chunk);
            } else if ("1".equals(managementMode)) {
                orgCondition = contractMaster.collectionEmployeeCode.in(chunk);
            } else {
                // OR 1번 쿼리: (수금 IN chunk) OR (모집 IN chunk)
                orgCondition = contractMaster.collectionEmployeeCode.in(chunk)
                        .or(contractMaster.recruitEmployeeCode.in(chunk));
            }

            queryFactory.selectFrom(contractMaster)
                    .where(baseConditions, orgCondition)
                    .fetch()
                    .forEach(c -> {
                        String key = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber();
                        merged.putIfAbsent(key, c);
                    });
            chunkCount++;
            log.info("[PERF-CM-QDsl] search chunk#{} {}건 mode={}: {}ms",
                    chunkCount, chunk.size(), managementMode, System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-CM-QDsl] search 전체: {}ms, {}청크, {}건, mode={}",
                System.currentTimeMillis() - t0, chunkCount, merged.size(), managementMode);
        return new ArrayList<>(merged.values());
    }

    // ======================== public static BooleanExpression 헬퍼 ========================

    public static BooleanExpression insuranceCompanyCodeEq(String insuranceCompanyCode) {
        return StringUtils.hasText(insuranceCompanyCode)
                ? contractMaster.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    public static BooleanExpression policyNumberEq(String policyNumber) {
        return StringUtils.hasText(policyNumber)
                ? contractMaster.policyNumber.eq(policyNumber) : null;
    }

    /** 계약일자 >= (하이픈 제거) */
    public static BooleanExpression contractDateGoe(String from) {
        if (!StringUtils.hasText(from)) return null;
        return contractMaster.contractDate.goe(from.replace("-", ""));
    }

    /** 계약일자 <= (하이픈 제거) */
    public static BooleanExpression contractDateLoe(String to) {
        if (!StringUtils.hasText(to)) return null;
        return contractMaster.contractDate.loe(to.replace("-", ""));
    }

    public static BooleanExpression contractStatusEq(String contractStatus) {
        return StringUtils.hasText(contractStatus)
                ? contractMaster.contractStatus.eq(contractStatus) : null;
    }

    /** 특정 계약상태 제외 (예: C04 철회) */
    public static BooleanExpression contractStatusNe(String contractStatus) {
        return StringUtils.hasText(contractStatus)
                ? contractMaster.contractStatus.ne(contractStatus) : null;
    }

    /** 여러 계약상태 제외 (예: C04 철회, C02 미성립) */
    public static BooleanExpression contractStatusNotIn(String... statuses) {
        if (statuses == null || statuses.length == 0) return null;
        return contractMaster.contractStatus.notIn(statuses);
    }

    public static BooleanExpression contractorNameLike(String contractorName) {
        return StringUtils.hasText(contractorName)
                ? contractMaster.contractorName.contains(contractorName) : null;
    }

    public static BooleanExpression insuredNameLike(String insuredName) {
        return StringUtils.hasText(insuredName)
                ? contractMaster.insuredName.contains(insuredName) : null;
    }

    public static BooleanExpression recruitEmployeeCodeEq(String recruitEmployeeCode) {
        return StringUtils.hasText(recruitEmployeeCode)
                ? contractMaster.recruitEmployeeCode.eq(recruitEmployeeCode) : null;
    }

    public static BooleanExpression collectionEmployeeCodeEq(String collectionEmployeeCode) {
        return StringUtils.hasText(collectionEmployeeCode)
                ? contractMaster.collectionEmployeeCode.eq(collectionEmployeeCode) : null;
    }

    /** 계약구분 eq + OR isNull (MegaNet 패턴: 장기 조회 시 NULL 포함) */
    public static BooleanExpression contractTypeEqOrNull(String contractType) {
        if (!StringUtils.hasText(contractType)) return null;
        return contractMaster.contractType.eq(contractType)
                .or(contractMaster.contractType.isNull());
    }

    /** 생손보구분: "life"->'생%', "nonlife"->'손%', else->eq */
    public static BooleanExpression insuranceTypeCodeFilter(String insuranceTypeCode) {
        if (!StringUtils.hasText(insuranceTypeCode)) return null;
        if ("life".equals(insuranceTypeCode)) {
            return contractMaster.insuranceTypeCode.startsWith("생");
        } else if ("nonlife".equals(insuranceTypeCode)) {
            return contractMaster.insuranceTypeCode.startsWith("손");
        }
        return contractMaster.insuranceTypeCode.eq(insuranceTypeCode);
    }

    public static BooleanExpression productGroupEq(String productGroup) {
        return StringUtils.hasText(productGroup)
                ? contractMaster.productGroup.eq(productGroup) : null;
    }

    /** 수금상태: "정상"->(isNull OR "" OR "정상"), else->eq */
    public static BooleanExpression collectionStatusEq(String collectionStatus) {
        if (!StringUtils.hasText(collectionStatus)) return null;
        if ("정상".equals(collectionStatus)) {
            return contractMaster.Status.isNull()
                    .or(contractMaster.Status.eq(""))
                    .or(contractMaster.Status.eq("정상"));
        }
        return contractMaster.Status.eq(collectionStatus);
    }

    /** 계약이관구분: "00"->(isNull OR ""), else->eq */
    public static BooleanExpression contractTransferTypeEq(String contractTransferType) {
        if (!StringUtils.hasText(contractTransferType)) return null;
        if ("00".equals(contractTransferType)) {
            return contractMaster.contractTransferType.isNull()
                    .or(contractMaster.contractTransferType.eq(""));
        }
        return contractMaster.contractTransferType.eq(contractTransferType);
    }

    /** 최종납입월도 BETWEEN (하이픈 제거) */
    public static BooleanExpression lastPaymentMonthBetween(String from, String to) {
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

    /** 계약일자의 YYYYMM 범위 필터 (미유지 화면용) */
    public static BooleanExpression contractDateMonthBetween(String monthFrom, String monthTo) {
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

    /**
     * 신계약마감: 반송+미결/미응답 건 제외 (MegaNet SP 동일 로직)
     * - 계약상세상태=06(반송) AND (계약상태_원수사=NULL/빈값/미결) → 제외
     * - 계약상세상태=04(미결) AND 계약상태_원수사=미결 → 제외
     */
    public static BooleanExpression excludeInvalidClosingRecords() {
        BooleanExpression reject06 = contractMaster.contractDetailStatus.eq("06")
                .and(contractMaster.contractStatusInsurer.isNull()
                        .or(contractMaster.contractStatusInsurer.eq(""))
                        .or(contractMaster.contractStatusInsurer.eq("미결")));
        BooleanExpression reject04 = contractMaster.contractDetailStatus.eq("04")
                .and(contractMaster.contractStatusInsurer.isNotNull()
                        .and(contractMaster.contractStatusInsurer.eq("미결")));
        return reject06.not().and(reject04.not());
    }

    /**
     * 미유지(연체,실효) VIEW 조건 pushdown
     * — 계약상태 IN (C01, C06, C07, C08)
     * — 계약구분 NOT IN (자동차, 일반)
     * — 납입주기 = 월납
     * — 계약상세상태 제외 목록
     * — 최종납입월도 또는 계약일자 비어있지 않음
     */
    public static BooleanBuilder overdueLapsedViewConditions() {
        BooleanBuilder b = new BooleanBuilder();
        b.and(contractMaster.contractStatus.in("C01", "C06", "C07", "C08"));
        b.and(contractMaster.contractType.isNull()
                .or(contractMaster.contractType.notIn("자동차", "일반")));
        b.and(contractMaster.paymentCycle.eq("월납"));
        b.and(contractMaster.contractDetailStatus.isNull()
                .or(contractMaster.contractDetailStatus.notIn(
                        "05", "07", "08", "09", "10", "11", "14", "16", "17", "18", "19", "20", "21", "22")));
        b.and(
                contractMaster.lastPaymentMonth.isNotNull().and(contractMaster.lastPaymentMonth.ne(""))
                .or(contractMaster.contractDate.isNotNull().and(contractMaster.contractDate.ne("")))
        );
        return b;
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
}
