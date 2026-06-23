package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement.collectionNumberManagement;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement2.collectionNumberManagement2;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 계약마스터 QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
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
     * 계약마스터 목록 조회 (통합) — null 파라미터는 조건에서 제외
     * 조직필터: orgStoreCodes(BFS 하위 점포코드) + latestMonth → DB 서브쿼리 1회
     */
    public List<ContractMaster> search(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String collectionStatus, String contractTransferType,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String managementMode, Collection<String> orgStoreCodes, String latestMonth) {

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

        applyOrgSubquery(base, orgStoreCodes, latestMonth, managementMode);

        long t0 = System.currentTimeMillis();
        List<ContractMaster> result = queryFactory.selectFrom(contractMaster)
                .where(base).fetch();
        log.info("[PERF-CM-QDsl] search(서브쿼리): {}ms, 점포{}개, {}건, mode={}",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size(), managementMode);
        return result;
    }

    /**
     * 미유지(연체,실효) 조회 — overdueLapsedViewConditions 포함, contractMonthFrom/To는 YYYYMM 범위
     */
    public List<ContractMaster> searchOverdueLapsed(
            String insuranceCompanyCode, String insuranceTypeCode,
            String policyNumber, String contractMonthFrom, String contractMonthTo,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String contractorName, String insuredName, String employeeCode,
            Collection<String> orgStoreCodes, String latestMonth) {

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
        applyOrgSubquery(base, orgStoreCodes, latestMonth, "1");

        long t0 = System.currentTimeMillis();
        List<ContractMaster> result = queryFactory.selectFrom(contractMaster)
                .where(base).fetch();
        log.info("[PERF-CM-QDsl] searchOverdueLapsed(서브쿼리): {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size());
        return result;
    }

    // ======================== 단건 조회 / 저장 ========================

    /** 단건 조회 (composite key) */
    public Optional<ContractMaster> findById(ContractMaster.Id id) {
        ContractMaster found = em.find(ContractMaster.class, id);
        return Optional.ofNullable(found);
    }

    /** 복합키(보험사코드+증권번호) 배치 조회 — 보험사코드별 그룹핑 후 IN 조회 (N+1 방지) */
    public List<ContractMaster> findByCompositeKeys(Set<String> compositeKeys) {
        if (compositeKeys == null || compositeKeys.isEmpty()) return Collections.emptyList();
        // 보험사코드별로 증권번호 그룹핑
        Map<String, List<String>> grouped = new HashMap<>();
        for (String key : compositeKeys) {
            String[] parts = key.split("\\|", 2);
            if (parts.length == 2 && !parts[0].isEmpty()) {
                grouped.computeIfAbsent(parts[0], k -> new ArrayList<>()).add(parts[1]);
            }
        }
        List<ContractMaster> result = new ArrayList<>();
        for (Map.Entry<String, List<String>> entry : grouped.entrySet()) {
            List<String> pnList = entry.getValue();
            // 증권번호도 2000개씩 chunk
            for (int i = 0; i < pnList.size(); i += 2000) {
                List<String> chunk = pnList.subList(i, Math.min(i + 2000, pnList.size()));
                result.addAll(queryFactory.selectFrom(contractMaster)
                        .where(contractMaster.insuranceCompanyCode.eq(entry.getKey()),
                               contractMaster.policyNumber.in(chunk))
                        .fetch());
            }
        }
        return result;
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

    // ── 조직필터 서브쿼리 (공통) ──

    /**
     * 조직 필터 서브쿼리 적용 — orgStoreCodes(BFS 하위 점포코드) + latestMonth
     * WHERE 사원코드 IN (SELECT 사원코드 FROM SY_마감_사원마스터 WHERE 업적년월=:latestMonth AND 직상점포코드 IN (:orgStoreCodes))
     */
    private void applyOrgSubquery(BooleanBuilder base, Collection<String> orgStoreCodes, String latestMonth, String managementMode) {
        if (orgStoreCodes == null || orgStoreCodes.isEmpty()) return;

        var subquery = JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                .from(syClosingEmployeeMaster)
                .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                        .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)));

        if ("2".equals(managementMode)) {
            base.and(contractMaster.recruitEmployeeCode.in(subquery));
        } else if ("1".equals(managementMode)) {
            base.and(contractMaster.collectionEmployeeCode.in(subquery));
        } else {
            base.and(contractMaster.collectionEmployeeCode.in(subquery)
                    .or(contractMaster.recruitEmployeeCode.in(subquery)));
        }
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkInsuranceCompanyCode(String val) {
        if (val == null || val.isBlank()) return null;
        // 생보/손보 prefix (ISR1, ISR2) → startsWith, 개별 코드 (ISR101 등) → eq
        if (val.length() <= 4) return contractMaster.insuranceCompanyCode.startsWith(val);
        return contractMaster.insuranceCompanyCode.eq(val);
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

    /** 계약구분: 장기 조회 시 NULL 포함, 일반 조회 시 정확히 '일반'만 */
    private BooleanExpression checkContractType(String val) {
        if (val == null || val.isBlank()) return null;
        if ("장기".equals(val)) {
            return contractMaster.contractType.eq(val).or(contractMaster.contractType.isNull());
        }
        return contractMaster.contractType.eq(val);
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
}
