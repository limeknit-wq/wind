package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionException2.payCommissionException2;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster.unrecoveredMaster;

/**
 * 이전자금명세서 + 수수료건별리스트 전용 Repository
 * Pay_증권번호별수수료 + Pay_수수료_예외처리2 + 미환수마스터 + native SQL
 */
@Slf4j
@Repository
public class TransferFundSummaryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public TransferFundSummaryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ═══════════════════════════════════════════════════
    // PayPolicyNumberCommission — 3 public methods
    // ═══════════════════════════════════════════════════

    /**
     * 통합 엔티티 검색 (수수료건별리스트 + 수수료명세상세 + 보험사급여상세 공통).
     * null 파라미터는 조건에서 제외.
     *
     * @param headquartersCode 이전자금명세서용 본부코드 (본부코드 eq)
     * @param orgStoreCode     수수료건별리스트용 조직코드 (5레벨 중 하나 eq — BFS 불필요)
     */
    public List<PayPolicyNumberCommission> search(
            String performanceMonth,
            String headquartersCode,
            String orgStoreCode,
            String partnerCompany,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode) {
        return search(performanceMonth, headquartersCode, orgStoreCode,
                partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode, null);
    }

    public List<PayPolicyNumberCommission> search(
            String performanceMonth,
            String headquartersCode,
            String orgStoreCode,
            String partnerCompany,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName) {

        return queryFactory.selectFrom(payPolicyNumberCommission)
                .where(buildWhere(performanceMonth, headquartersCode, orgStoreCode, null,
                        partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                        commissionName))
                .orderBy(payPolicyNumberCommission.employeeCode.asc(), payPolicyNumberCommission.policyNumber.asc())
                .fetch();
    }

    /**
     * 수수료건별리스트용 Tuple 프로젝션 — raw rows 반환.
     * SP GROUP BY는 키 23개라 실질 합산 거의 없음 (162,493→162,491 = 2건만 합산).
     * 서비스에서 mergeBySpGroupBy로 후처리.
     */
    public List<Tuple> searchTuples(
            String performanceMonth,
            String headquartersCode,
            String orgStoreCode, String orgStoreLevel,
            String partnerCompany,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName, boolean isCollection) {

        var q = payPolicyNumberCommission;
        return queryFactory
                .select(q.employeeCode, q.policyNumber, q.productType, q.productName,
                        q.contractDate, q.partnerCompany, q.contractorName, q.paymentMethod,
                        q.paymentInstallment, q.category, q.vehicleNumber, q.detailType,
                        q.lastPaymentDate, q.status, q.premium, q.convertedPremium, q.oaConversion,
                        q.firstCommission, q.maintenanceCommission, q.refundCommission, q.otherCommission,
                        q.collectionCommission, q.autoProportionalCommission, q.autoPerformanceCommission,
                        q.insuranceType, q.collectionEmployeeCode, q.collectionHeadquartersCode)
                .from(q)
                .where(buildWhere(performanceMonth, headquartersCode, orgStoreCode, orgStoreLevel,
                        partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                        commissionName, isCollection))
                .orderBy(q.employeeCode.asc(), q.policyNumber.asc())
                .fetch();
    }

    /** 공통 WHERE 절 빌더 */
    private BooleanBuilder buildWhere(
            String performanceMonth, String headquartersCode,
            String orgStoreCode, String orgStoreLevel,
            String partnerCompany, String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName, boolean isCollection) {
        return new BooleanBuilder()
                .and(payPolicyNumberCommission.performanceMonth.eq(performanceMonth))
                .and(isCollection ? checkCollectionHeadquartersCode(headquartersCode) : checkHeadquartersCode(headquartersCode))
                .and(orgFilter(orgStoreCode, orgStoreLevel, isCollection))
                .and(checkPartnerCompany(partnerCompany))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkInsuranceType(insuranceCompanyCode, insuranceTypeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCommissionName(commissionName));
    }

    /** 기존 호환: isCollection 없는 버전 */
    private BooleanBuilder buildWhere(
            String performanceMonth, String headquartersCode,
            String orgStoreCode, String orgStoreLevel,
            String partnerCompany, String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName) {
        return buildWhere(performanceMonth, headquartersCode, orgStoreCode, orgStoreLevel,
                partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                commissionName, false);
    }

    /** 수금본부코드 매칭 */
    private BooleanExpression checkCollectionHeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isBlank())
                ? payPolicyNumberCommission.collectionHeadquartersCode.eq(headquartersCode) : null;
    }

    /**
     * 수수료 명세표 — 보험사+상세구분별 건수/보험료/환산/수수료 집계
     * GROUP BY partnerCompany, detailType
     */
    public List<Map<String, Object>> findSpecTable(String performanceMonth, String storeCode) {
        var q = payPolicyNumberCommission;
        List<Tuple> rows = queryFactory
                .select(q.partnerCompany, q.detailType,
                        q.policyNumber.countDistinct(),
                        q.premium.coalesce(0L).sum(),
                        q.convertedPremium.coalesce(0L).sum(),
                        q.firstCommission.coalesce(0L).sum().add(q.maintenanceCommission.coalesce(0L).sum()))
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        checkHeadquartersCode(storeCode))
                .groupBy(q.partnerCompany, q.detailType)
                .orderBy(q.partnerCompany.asc(), q.detailType.asc())
                .fetch();

        List<Map<String, Object>> result = new ArrayList<>();
        for (Tuple t : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            String pc = t.get(q.partnerCompany);
            m.put("partnerCompany", pc);
            m.put("insurerType", pc != null && pc.startsWith("ISR1") ? "생보" : "손보");
            m.put("detailType", t.get(q.detailType));
            m.put("count", t.get(2, Long.class));
            m.put("premium", t.get(3, Long.class));
            m.put("convertedPremium", t.get(4, Long.class));
            m.put("commission", t.get(5, Long.class));
            result.add(m);
        }
        return result;
    }

    /**
     * ① 수입수수료 = SUM(초회수수료 + 유지수수료) FROM Pay_증권번호별수수료 WHERE 구분='정상'
     * SP: P_시재표_당기순이익계산_이전자금 — "and 구분 = '정상'"
     */
    public long sumIncomeCommission(String performanceMonth, String storeCode) {
        NumberExpression<Long> sum = payPolicyNumberCommission.firstCommission.coalesce(0L)
                .add(payPolicyNumberCommission.maintenanceCommission.coalesce(0L));

        Long result = queryFactory
                .select(sum.sum())
                .from(payPolicyNumberCommission)
                .where(payPolicyNumberCommission.performanceMonth.eq(performanceMonth),
                        payPolicyNumberCommission.category.eq("정상"),
                        checkHeadquartersCode(storeCode))
                .fetchOne();
        return result != null ? result : 0L;
    }

    // ═══════════════════════════════════════════════════
    // PayCommissionException2 — 2 public methods
    // ═══════════════════════════════════════════════════

    /**
     * Pay_수수료_예외처리2 통합 집계 (②③⑥⑧⑩을 CASE WHEN 단일 쿼리로)
     * SP: P_시재표_당기순이익계산_이전자금 기준
     *
     * @return long[8]: {r2_pay, r2_ded, r3_pay, r3_ded, r6_sum, r8, r10_pay, r10_ded}
     */
    public long[] sumAllExceptionAmounts(String performanceMonth, String storeCode) {
        var q = payCommissionException2;

        // ② 분담금 반영: 분담금반영여부='Y' AND 과표여부='Y' (SP 정합)
        var r2Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r2Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ③ 분담금 미반영: 분담금반영여부 NOT IN ('Y') AND 과표여부='Y' (SP 정합)
        var r3Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.ne("Y")
                        .and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r3Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.ne("Y")
                        .and(q.taxBaseYn.eq("Y")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ⑥ (기)공제세액 대상 지급액합계: 기지급공제여부='Y' AND 과표여부='Y' AND 원천세공제여부='Y' (SP 정합)
        var r6Sum = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y")
                        .and(q.taxBaseYn.eq("Y"))
                        .and(q.withholdingTaxDeductionYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ⑧ (기)지급정산금: 기지급공제여부='Y' AND 과표여부='Y' (SP 정합)
        var r8 = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ⑩ 세후공제액: 과표여부 NOT IN ('Y') (SP 정합 — 과표여부가 'N', NULL, 빈값 모두 포함)
        var r10Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.taxBaseYn.ne("Y"))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r10Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.taxBaseYn.ne("Y"))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        Tuple result = queryFactory
                .select(r2Pay, r2Ded, r3Pay, r3Ded, r6Sum, r8, r10Pay, r10Ded)
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode))
                .fetchOne();

        if (result == null) return new long[]{0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L};
        long[] out = new long[8];
        for (int i = 0; i < 8; i++) {
            Long v = result.get(i, Long.class);
            out[i] = v != null ? v : 0L;
        }
        return out;
    }

    /**
     * 원천세기공제 + 기지급공제: 사원별 CASE WHEN 1회 쿼리 (기존 2회→1회).
     * @return [0]=withholdingTaxMap, [1]=previousPaymentMap
     */
    @SuppressWarnings("unchecked")
    public Map<String, Long>[] sumExceptionAmountsByEmployee(String performanceMonth, String storeCode) {
        var q = payCommissionException2;

        var withholdingSum = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.withholdingTaxDeductionYn.eq("Y")).then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var prevPaymentSum = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y")).then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();

        List<Tuple> rows = queryFactory
                .select(q.collectionEmployee, withholdingSum, prevPaymentSum)
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode))
                .groupBy(q.collectionEmployee)
                .fetch();

        Map<String, Long> withholdingMap = new HashMap<>();
        Map<String, Long> prevPaymentMap = new HashMap<>();
        for (Tuple t : rows) {
            String emp = t.get(q.collectionEmployee);
            Long wh = t.get(1, Long.class);
            Long pp = t.get(2, Long.class);
            if (wh != null && wh != 0L) withholdingMap.put(emp, wh);
            if (pp != null && pp != 0L) prevPaymentMap.put(emp, pp);
        }
        return new Map[]{withholdingMap, prevPaymentMap};
    }

    // ═══════════════════════════════════════════════════
    // Other tables — 3 public methods (unchanged)
    // ═══════════════════════════════════════════════════

    /**
     * 미환수수수료당월환수액: 사원별 SUM(환수금액) WHERE 미환수일자 LIKE :YYYYMM%
     */
    public Map<String, Long> sumUnrecoveredRefundByEmployee(String performanceMonth) {
        // performanceMonth = "202201" → 미환수일자 BETWEEN "20220101" AND "20220131"
        String dateFrom = performanceMonth + "01";
        String dateTo = performanceMonth + "31";
        List<Tuple> rows = queryFactory
                .select(unrecoveredMaster.employeeCode, unrecoveredMaster.refundAmount.coalesce(0L).sum())
                .from(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.between(dateFrom, dateTo))
                .groupBy(unrecoveredMaster.employeeCode)
                .fetch();
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            result.put(t.get(unrecoveredMaster.employeeCode), t.get(1, Long.class));
        }
        return result;
    }

    /**
     * 당월예치액: 위험예치준비금 테이블에서 업적년월 기준 사원별 SUM(당월적립액)
     * module-6-accounting 순환의존 회피를 위해 native SQL 사용
     */
    @SuppressWarnings("unchecked")
    public Map<String, Long> sumMonthlyDepositByEmployee(String performanceMonth) {
        String sql = "SELECT 사원코드, SUM(당월적립액) FROM 위험예치준비금 WHERE 업적년월 = :month GROUP BY 사원코드";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("month", performanceMonth)
                .getResultList();
        Map<String, Long> result = new HashMap<>();
        for (Object[] row : rows) {
            String emp = (String) row[0];
            Number sum = (Number) row[1];
            if (emp != null && sum != null) {
                result.put(emp, sum.longValue());
            }
        }
        return result;
    }

    /**
     * 계약마스터에서 (보험사코드+증권번호) → 상품명 벌크 조회.
     * Pay_증권번호별수수료.상품명이 비어있는 건에 대해 enrichment용으로 사용.
     * MSSQL IN절 2100 제한 회피를 위해 2000건씩 청크 분할.
     */
    @SuppressWarnings("unchecked")
    public Map<String, String> findProductNamesByPolicyKeys(Set<String> policyKeys) {
        // policyKeys = "ISR107|205468348" 형태의 Set
        Map<String, String> result = new HashMap<>();
        if (policyKeys == null || policyKeys.isEmpty()) return result;

        // 보험사코드별로 그룹핑하여 IN절 최적화
        Map<String, List<String>> byInsurer = new HashMap<>();
        for (String key : policyKeys) {
            int sep = key.indexOf('|');
            if (sep < 0) continue;
            String insurer = key.substring(0, sep);
            String policy = key.substring(sep + 1);
            byInsurer.computeIfAbsent(insurer, k -> new ArrayList<>()).add(policy);
        }

        for (var entry : byInsurer.entrySet()) {
            String insurerCode = entry.getKey();
            List<String> policies = entry.getValue();

            // 2000건씩 청크 분할 — SQL 리터럴 인라인 (MSSQL 2100 파라미터 제한 회피 + nvarchar 변환 방지)
            for (int i = 0; i < policies.size(); i += 2000) {
                List<String> chunk = policies.subList(i, Math.min(i + 2000, policies.size()));
                String inLiteral = chunk.stream()
                        .map(p -> "'" + p.replace("'", "''") + "'")
                        .collect(java.util.stream.Collectors.joining(","));
                @SuppressWarnings("unchecked")
                List<Object[]> rows = em.createNativeQuery(
                        "SELECT 증권번호, 상품명 FROM 계약마스터 WITH (NOLOCK) " +
                        "WHERE 보험사코드 = '" + insurerCode.replace("'", "''") + "' " +
                        "AND 증권번호 IN (" + inLiteral + ") AND 상품명 IS NOT NULL AND 상품명 != ''")
                        .getResultList();
                for (Object[] row : rows) {
                    String pn = (String) row[0];
                    String name = (String) row[1];
                    if (pn != null && name != null) {
                        result.put(insurerCode + "|" + pn, name);
                    }
                }
            }
        }
        return result;
    }

    // ═══════════════════════════════════════════════════
    // Shared BooleanExpression helpers (private)
    // ═══════════════════════════════════════════════════

    /** 본부코드 정확 매칭 */
    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isBlank())
                ? payPolicyNumberCommission.headquartersCode.eq(headquartersCode) : null;
    }

    /** 보험사코드 정확 매칭 (이전자금명세서용 partnerCompany) */
    private BooleanExpression checkPartnerCompany(String partnerCompany) {
        return (partnerCompany != null && !partnerCompany.isBlank())
                ? payPolicyNumberCommission.partnerCompany.eq(partnerCompany) : null;
    }

    /**
     * 조직필터: 수수료 테이블의 조직코드 컬럼으로 직접 필터.
     * SP 로직: 선택한 레벨의 컬럼만 eq, 하위 레벨은 필터 안 걸어서 전부 포함.
     *
     * 표준 모드 → 모집 조직코드 (본부코드/지사코드/지점코드/센터코드/팀코드)
     * 수금 모드 → 수금 조직코드 (수금본부코드/수금지사코드/수금지점코드/수금센터코드/수금팀코드)
     */
    public BooleanExpression orgFilter(String orgStoreCode, String storeLevel, boolean isCollection) {
        if (orgStoreCode == null || orgStoreCode.isBlank()) return null;
        var q = payPolicyNumberCommission;
        if (storeLevel == null) storeLevel = "";

        if (isCollection) {
            switch (storeLevel) {
                case "1": return q.collectionHeadquartersCode.eq(orgStoreCode);
                case "2": return q.collectionBranchCode.eq(orgStoreCode);
                case "4": return q.collectionSubBranchCode.eq(orgStoreCode);
                case "5": return q.collectionCenterCode.eq(orgStoreCode);
                case "6": return q.collectionTeamCode.eq(orgStoreCode);
                default:
                    return q.collectionHeadquartersCode.eq(orgStoreCode)
                        .or(q.collectionBranchCode.eq(orgStoreCode))
                        .or(q.collectionSubBranchCode.eq(orgStoreCode))
                        .or(q.collectionCenterCode.eq(orgStoreCode))
                        .or(q.collectionTeamCode.eq(orgStoreCode));
            }
        } else {
            switch (storeLevel) {
                case "1": return q.headquartersCode.eq(orgStoreCode);
                case "2": return q.branchCode.eq(orgStoreCode);
                case "4": return q.subBranchCode.eq(orgStoreCode);
                case "5": return q.centerCode.eq(orgStoreCode);
                case "6": return q.teamCode.eq(orgStoreCode);
                default:
                    return q.headquartersCode.eq(orgStoreCode)
                        .or(q.branchCode.eq(orgStoreCode))
                        .or(q.subBranchCode.eq(orgStoreCode))
                        .or(q.centerCode.eq(orgStoreCode))
                        .or(q.teamCode.eq(orgStoreCode));
            }
        }
    }

    /** 기존 호환: 모집 모드 기본 */
    private BooleanExpression orgFilter(String orgStoreCode, String storeLevel) {
        return orgFilter(orgStoreCode, storeLevel, false);
    }

    /** 기존 호환: 레벨 없이 호출 시 5레벨 OR 폴백 */
    private BooleanExpression orgFilter(String orgStoreCode) {
        return orgFilter(orgStoreCode, null, false);
    }

    /** 보험사코드 정확 매칭 (수수료건별리스트용 insuranceCompanyCode) */
    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? payPolicyNumberCommission.partnerCompany.eq(insuranceCompanyCode) : null;
    }

    /** 생보(ISR1%)/손보(ISR2%) 타입 필터 — insuranceCompanyCode가 없을 때만 적용 */
    private BooleanExpression checkInsuranceType(String insuranceCompanyCode, String insuranceTypeCode) {
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) return null;
        if (insuranceTypeCode == null || insuranceTypeCode.isBlank()) return null;
        if ("생보".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
            return payPolicyNumberCommission.partnerCompany.startsWith("ISR1");
        } else if ("손보".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
            return payPolicyNumberCommission.partnerCompany.startsWith("ISR2");
        }
        return null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? payPolicyNumberCommission.policyNumber.eq(policyNumber) : null;
    }

    /**
     * 사원코드 필터 — SP: 수령사원코드 LIKE @사원코드+'%'
     * 모집(수령)사원코드 OR 수금사원코드 prefix match
     */
    private BooleanExpression checkEmployeeCode(String employeeCode) {
        if (employeeCode == null || employeeCode.isBlank()) return null;
        return payPolicyNumberCommission.employeeCode.startsWith(employeeCode)
                .or(payPolicyNumberCommission.collectionEmployeeCode.startsWith(employeeCode));
    }

    /**
     * 조회구분(구분) 필터 — SP P_Pay_증권번호별수수료 로직 일치:
     *   정상: 구분 LIKE '정상%'
     *   예외: 구분 <> '정상' (Pay_증권번호별수수료에서만, 예외처리2 UNION은 Controller에서)
     *   시책제외: 구분 NOT IN ('비과표') AND 상태 <> '시책'
     *   전체: 필터 없음
     */
    private BooleanBuilder checkCommissionName(String commissionName) {
        if (commissionName == null || commissionName.isBlank() || "전체".equals(commissionName)) return null;
        BooleanBuilder b = new BooleanBuilder();
        switch (commissionName) {
            case "정상":
                b.and(payPolicyNumberCommission.category.startsWith("정상"));
                break;
            case "예외":
                b.and(payPolicyNumberCommission.category.ne("정상"));
                break;
            case "시책제외":
                b.and(payPolicyNumberCommission.category.notIn("비과표"));
                b.and(payPolicyNumberCommission.status.ne("시책"));
                break;
            default:
                b.and(payPolicyNumberCommission.category.eq(commissionName));
                break;
        }
        return b;
    }
}
