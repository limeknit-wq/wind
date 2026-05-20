package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement.collectionNumberManagement;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement2.collectionNumberManagement2;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;

/**
 * 계약마스터 QueryDSL Repository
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

    // ======================== 메인 조회 ========================

    /**
     * 계약마스터 목록 조회 (통합) — null 파라미터는 조건에서 제외, orgEmployeeCodes는 자동 청크 분할
     */
    public List<ContractMaster> search(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String collectionStatus, String contractTransferType,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String managementMode, Set<String> orgEmployeeCodes, int chunkSize) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractDateRange(contractDateFrom, contractDateTo))
                .and(checkContractStatus(contractStatus))
                .and(checkContractorName(contractorName))
                .and(checkInsuredName(insuredName))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkContractType(contractType))
                .and(checkInsuranceTypeCode(insuranceTypeCode))
                .and(checkProductGroup(productGroup))
                .and(checkCollectionStatus(collectionStatus))
                .and(checkContractTransferType(contractTransferType))
                .and(checkLastPaymentMonthRange(lastPaymentMonthFrom, lastPaymentMonthTo));

        return executeChunkedSearch(base, orgEmployeeCodes, managementMode, chunkSize);
    }

    /**
     * 미유지(연체,실효) 조회 — overdueLapsedViewConditions 포함, contractMonthFrom/To는 YYYYMM 범위
     */
    public List<ContractMaster> searchOverdueLapsed(
            String insuranceCompanyCode, String insuranceTypeCode,
            String policyNumber, String contractMonthFrom, String contractMonthTo,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String contractorName, String insuredName, String employeeCode,
            Set<String> orgEmployeeCodes) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkInsuranceTypeCode(insuranceTypeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractDateMonthRange(contractMonthFrom, contractMonthTo))
                .and(checkLastPaymentMonthRange(lastPaymentMonthFrom, lastPaymentMonthTo))
                .and(checkContractorName(contractorName))
                .and(checkInsuredName(insuredName))
                .and(checkCollectionEmployeeCode(employeeCode));
        base.and(overdueLapsedViewConditions());

        // 미유지: 수금사원코드만 사용 → managementMode="1"
        return executeChunkedSearch(base, orgEmployeeCodes, "1", 2000);
    }

    // ======================== 단건 조회 / 저장 ========================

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

    /** 보험사명 조회 (증번관리 테이블) — DISTINCT (보험사코드, 보험사명) */
    public List<Tuple> findDistinctInsuranceCompanyNames() {
        return queryFactory
                .select(collectionNumberManagement.insuranceCompanyCode,
                        collectionNumberManagement.insuranceCompanyName)
                .distinct()
                .from(collectionNumberManagement)
                .where(collectionNumberManagement.insuranceCompanyCode.isNotNull(),
                       collectionNumberManagement.insuranceCompanyName.isNotNull())
                .fetch();
    }

    /** 보험사명 조회 (증번관리2 테이블) — DISTINCT (보험사코드, 보험사명) */
    public List<Tuple> findDistinctInsuranceCompanyNames2() {
        return queryFactory
                .select(collectionNumberManagement2.insuranceCompanyCode,
                        collectionNumberManagement2.insuranceCompanyName)
                .distinct()
                .from(collectionNumberManagement2)
                .where(collectionNumberManagement2.insuranceCompanyCode.isNotNull(),
                       collectionNumberManagement2.insuranceCompanyName.isNotNull())
                .fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkInsuranceCompanyCode(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.insuranceCompanyCode.eq(val) : null;
    }

    private BooleanExpression checkPolicyNumber(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.policyNumber.eq(val) : null;
    }

    private BooleanExpression checkContractStatus(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.contractStatus.eq(val) : null;
    }

    private BooleanExpression checkContractorName(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.contractorName.contains(val) : null;
    }

    private BooleanExpression checkInsuredName(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.insuredName.contains(val) : null;
    }

    private BooleanExpression checkRecruitEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.recruitEmployeeCode.eq(val) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.collectionEmployeeCode.eq(val) : null;
    }

    /** 계약구분 eq + OR isNull (MegaNet 패턴: 장기 조회 시 NULL 포함) */
    private BooleanExpression checkContractType(String val) {
        if (val == null || val.isBlank()) return null;
        return contractMaster.contractType.eq(val).or(contractMaster.contractType.isNull());
    }

    /** 생손보구분: "life"->'생%', "nonlife"->'손%', else->eq */
    private BooleanExpression checkInsuranceTypeCode(String val) {
        if (val == null || val.isBlank()) return null;
        if ("life".equals(val)) return contractMaster.insuranceTypeCode.startsWith("생");
        if ("nonlife".equals(val)) return contractMaster.insuranceTypeCode.startsWith("손");
        return contractMaster.insuranceTypeCode.eq(val);
    }

    private BooleanExpression checkProductGroup(String val) {
        return (val != null && !val.isBlank()) ? contractMaster.productGroup.eq(val) : null;
    }

    /** 수금상태: "정상"->(isNull OR "" OR "정상"), else->eq */
    private BooleanExpression checkCollectionStatus(String val) {
        if (val == null || val.isBlank()) return null;
        if ("정상".equals(val)) {
            return contractMaster.Status.isNull()
                    .or(contractMaster.Status.eq(""))
                    .or(contractMaster.Status.eq("정상"));
        }
        return contractMaster.Status.eq(val);
    }

    /** 계약이관구분: "00"->(isNull OR ""), else->eq */
    private BooleanExpression checkContractTransferType(String val) {
        if (val == null || val.isBlank()) return null;
        if ("00".equals(val)) {
            return contractMaster.contractTransferType.isNull()
                    .or(contractMaster.contractTransferType.eq(""));
        }
        return contractMaster.contractTransferType.eq(val);
    }

    /** 계약일자 범위 (하이픈 제거) */
    private BooleanExpression checkContractDateRange(String from, String to) {
        String f = (from != null && !from.isBlank()) ? from.replace("-", "") : null;
        String t = (to != null && !to.isBlank()) ? to.replace("-", "") : null;

        if (f != null && t != null) {
            return contractMaster.contractDate.goe(f).and(contractMaster.contractDate.loe(t));
        }
        if (f != null) return contractMaster.contractDate.goe(f);
        if (t != null) return contractMaster.contractDate.loe(t);
        return null;
    }

    /** 최종납입월도 범위 (하이픈 제거) */
    private BooleanExpression checkLastPaymentMonthRange(String from, String to) {
        String normFrom = (from != null) ? from.replace("-", "") : null;
        String normTo = (to != null) ? to.replace("-", "") : null;
        boolean hasFrom = normFrom != null && !normFrom.isBlank();
        boolean hasTo = normTo != null && !normTo.isBlank();

        if (hasFrom && hasTo) return contractMaster.lastPaymentMonth.between(normFrom, normTo);
        if (hasFrom) return contractMaster.lastPaymentMonth.goe(normFrom);
        if (hasTo) return contractMaster.lastPaymentMonth.loe(normTo);
        return null;
    }

    /** 계약일자의 YYYYMM 범위 필터 (미유지 화면용) — YYYYMM → YYYYMMDD 변환 */
    private BooleanExpression checkContractDateMonthRange(String monthFrom, String monthTo) {
        String normFrom = (monthFrom != null) ? monthFrom.replace("-", "") : null;
        String normTo = (monthTo != null) ? monthTo.replace("-", "") : null;
        if (normFrom != null && normFrom.length() > 6) normFrom = normFrom.substring(0, 6);
        if (normTo != null && normTo.length() > 6) normTo = normTo.substring(0, 6);

        boolean hasFrom = normFrom != null && !normFrom.isBlank();
        boolean hasTo = normTo != null && !normTo.isBlank();
        if (!hasFrom && !hasTo) return null;

        String dateFrom = hasFrom ? normFrom + "01" : null;
        String dateTo = hasTo ? normTo + "31" : null;

        if (dateFrom != null && dateTo != null) {
            return contractMaster.contractDate.between(dateFrom, dateTo);
        }
        if (dateFrom != null) return contractMaster.contractDate.goe(dateFrom);
        return contractMaster.contractDate.loe(dateTo);
    }

    /**
     * 미유지(연체,실효) VIEW 조건
     * — 계약상태 IN (C01, C06, C07, C08)
     * — 계약구분 NOT IN (자동차, 일반)
     * — 납입주기 = 월납
     * — 계약상세상태 제외 목록
     * — 최종납입월도 또는 계약일자 비어있지 않음
     */
    private BooleanBuilder overdueLapsedViewConditions() {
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

    // ── private 청크 실행 ──

    private List<ContractMaster> executeChunkedSearch(
            BooleanBuilder baseConditions,
            Set<String> orgEmployeeCodes,
            String managementMode,
            int chunkSize) {

        long t0 = System.currentTimeMillis();

        // 조직필터 없음 → 단일 쿼리
        if (orgEmployeeCodes == null) {
            List<ContractMaster> result = queryFactory
                    .selectFrom(contractMaster)
                    .where(baseConditions)
                    .fetch();
            log.info("[PERF-CM-QDsl] search 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }
        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        // Hibernate persistence context clear + read-only mode
        em.clear();
        org.hibernate.Session session = em.unwrap(org.hibernate.Session.class);
        session.setDefaultReadOnly(true);

        // OR 모드: 수금+모집 양쪽 IN → 파라미터 2배이므로 청크 절반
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
            log.info("[PERF-CM-QDsl] chunk#{} {}건 mode={}: {}ms",
                    chunkCount, chunk.size(), managementMode, System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-CM-QDsl] 전체: {}ms, {}청크, {}건, mode={}",
                System.currentTimeMillis() - t0, chunkCount, merged.size(), managementMode);
        return new ArrayList<>(merged.values());
    }
}
