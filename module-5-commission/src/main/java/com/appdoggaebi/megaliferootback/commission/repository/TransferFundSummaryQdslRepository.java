package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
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
     * 통합 엔티티 검색 (이전자금명세서 + 수수료명세상세 + 보험사급여상세 공통).
     * 조직 레벨별 필터: 본부코드/지사코드/지점코드 각각 해당 컬럼으로 eq 매칭.
     * null 파라미터는 조건에서 제외.
     */
    public List<PayPolicyNumberCommission> search(
            String performanceMonth,
            String headquartersCode, String branchCode, String subBranchCode,
            String partnerCompany,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName) {

        return queryFactory.selectFrom(payPolicyNumberCommission)
                .where(buildWhere(performanceMonth, headquartersCode, branchCode, subBranchCode, null, null,
                        partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                        commissionName))
                .orderBy(payPolicyNumberCommission.employeeCode.asc(), payPolicyNumberCommission.policyNumber.asc())
                .fetch();
    }

    /**
     * 수수료건별리스트용 — 기존 시그니처 유지 (headquartersCode + orgStoreCode 방식)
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
                .where(buildWhereLegacy(performanceMonth, headquartersCode, orgStoreCode, orgStoreLevel,
                        partnerCompany, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                        commissionName, isCollection))
                .orderBy(q.employeeCode.asc(), q.policyNumber.asc())
                .fetch();
    }

    /** 공통 WHERE 절 빌더 — 조직 레벨별 필터 (이전자금명세서용) */
    private BooleanBuilder buildWhere(
            String performanceMonth,
            String headquartersCode, String branchCode, String subBranchCode,
            String orgStoreCode, String orgStoreLevel,
            String partnerCompany, String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName) {
        return new BooleanBuilder()
                .and(payPolicyNumberCommission.performanceMonth.eq(performanceMonth))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(orgFilter(orgStoreCode, orgStoreLevel, false))
                .and(checkPartnerCompany(partnerCompany))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkInsuranceType(insuranceCompanyCode, insuranceTypeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCommissionName(commissionName));
    }

    /** 기존 호환 WHERE 절 빌더 — 수수료건별리스트용 (headquartersCode + orgStoreCode 방식) */
    private BooleanBuilder buildWhereLegacy(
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

    /** 수금본부코드 매칭 */
    private BooleanExpression checkCollectionHeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isBlank())
                ? payPolicyNumberCommission.collectionHeadquartersCode.eq(headquartersCode) : null;
    }

    /**
     * 수수료 명세표 — 보험사별 유지/초회 분류별 건수/보험료/환산/수수료 집계.
     * 스크린샷 기준: 각 보험사에 대해 유지 행(유지수수료 합), 초회 행(초회수수료 합) 각각 출력.
     *
     * Native SQL로 CASE WHEN 분기하여 유지/초회 별도 집계:
     *   유지건수 = SUM(CASE WHEN 유지수수료 <> 0 THEN 1 ELSE 0 END)  -- 행 수 (MegaNet 기준)
     *   초회건수 = SUM(CASE WHEN 초회수수료 <> 0 THEN 1 ELSE 0 END)  -- 행 수 (MegaNet 기준)
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> findSpecTable(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode) {

        StringBuilder orgFilter = new StringBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank()) {
            orgFilter.append("AND 본부코드 = '").append(headquartersCode.replace("'", "''")).append("' ");
        }
        if (branchCode != null && !branchCode.isBlank()) {
            orgFilter.append("AND 지사코드 = '").append(branchCode.replace("'", "''")).append("' ");
        }
        if (subBranchCode != null && !subBranchCode.isBlank()) {
            orgFilter.append("AND 지점코드 = '").append(subBranchCode.replace("'", "''")).append("' ");
        }

        String sql = "SELECT 제휴사, "
                + "SUM(CASE WHEN ISNULL(유지수수료,0) <> 0 THEN 1 ELSE 0 END), "
                + "SUM(CASE WHEN ISNULL(유지수수료,0) <> 0 THEN ISNULL(보험료,0) ELSE 0 END), "
                + "SUM(CASE WHEN ISNULL(유지수수료,0) <> 0 THEN ISNULL(환산보험료,0) ELSE 0 END), "
                + "SUM(ISNULL(유지수수료,0)), "
                + "SUM(CASE WHEN ISNULL(초회수수료,0) <> 0 THEN 1 ELSE 0 END), "
                + "SUM(CASE WHEN ISNULL(초회수수료,0) <> 0 THEN ISNULL(보험료,0) ELSE 0 END), "
                + "SUM(CASE WHEN ISNULL(초회수수료,0) <> 0 THEN ISNULL(환산보험료,0) ELSE 0 END), "
                + "SUM(ISNULL(초회수수료,0)) "
                + "FROM Pay_증권번호별수수료 WITH (NOLOCK) "
                + "WHERE 업적년월 = '" + performanceMonth.replace("'", "''") + "' "
                + orgFilter
                + "GROUP BY 제휴사 ORDER BY 제휴사";

        List<Object[]> rows = em.createNativeQuery(sql).getResultList();
        List<Map<String, Object>> result = new ArrayList<>();

        for (Object[] row : rows) {
            String pc = str(row[0]);
            String insurerType = pc.startsWith("ISR1") ? "생보" : "손보";

            long maintCount = numLong(row[1]);
            long maintPremium = numLong(row[2]);
            long maintConverted = numLong(row[3]);
            long maintComm = numLong(row[4]);

            long firstCount = numLong(row[5]);
            long firstPremium = numLong(row[6]);
            long firstConverted = numLong(row[7]);
            long firstComm = numLong(row[8]);

            // 유지 행
            if (maintComm != 0L) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("partnerCompany", pc);
                m.put("insurerType", insurerType);
                m.put("detailType", "유지");
                m.put("count", maintCount);
                m.put("premium", maintPremium);
                m.put("convertedPremium", maintConverted);
                m.put("commission", maintComm);
                result.add(m);
            }
            // 초회 행
            if (firstComm != 0L) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("partnerCompany", pc);
                m.put("insurerType", insurerType);
                m.put("detailType", "초회");
                m.put("count", firstCount);
                m.put("premium", firstPremium);
                m.put("convertedPremium", firstConverted);
                m.put("commission", firstComm);
                result.add(m);
            }
        }
        return result;
    }

    /**
     * ① 수입수수료 = SUM(초회수수료 + 유지수수료) FROM Pay_증권번호별수수료 WHERE 구분='정상'
     * SP: P_시재표_당기순이익계산_이전자금 — "and 구분 = '정상'"
     */
    public long sumIncomeCommission(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode) {
        NumberExpression<Long> sum = payPolicyNumberCommission.firstCommission.coalesce(0L)
                .add(payPolicyNumberCommission.maintenanceCommission.coalesce(0L));

        BooleanBuilder where = new BooleanBuilder()
                .and(payPolicyNumberCommission.performanceMonth.eq(performanceMonth))
                .and(payPolicyNumberCommission.category.eq("정상"))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode));

        Long result = queryFactory
                .select(sum.sumAggregate())
                .from(payPolicyNumberCommission)
                .where(where)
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
    public long[] sumAllExceptionAmounts(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode) {
        var q = payCommissionException2;

        // ② 분담금 반영: 분담금반영여부='Y' AND 과표여부='Y' (SP 정합)
        var r2Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();
        var r2Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

        // ③ 분담금 미반영: 분담금반영여부 NOT IN ('Y') AND 과표여부='Y' (SP 정합)
        var r3Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.ne("Y")
                        .and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();
        var r3Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.ne("Y")
                        .and(q.taxBaseYn.eq("Y")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

        // ⑥ (기)공제세액 대상 지급액합계: 기지급공제여부='Y' AND 과표여부='Y' AND 원천세공제여부='Y' (SP 정합)
        var r6Sum = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y")
                        .and(q.taxBaseYn.eq("Y"))
                        .and(q.withholdingTaxDeductionYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

        // ⑧ (기)지급정산금: 기지급공제여부='Y' AND 과표여부='Y' (SP 정합)
        var r8 = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y").and(q.taxBaseYn.eq("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

        // ⑩ 세후공제액: 과표여부 NOT IN ('Y') (SP 정합 — 과표여부가 'N', NULL, 빈값 모두 포함)
        var r10Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.taxBaseYn.ne("Y"))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();
        var r10Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.taxBaseYn.ne("Y"))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

        BooleanBuilder where = new BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth))
                .and(checkException2HeadquartersCode(headquartersCode))
                .and(checkException2BranchCode(branchCode))
                .and(checkException2SubBranchCode(subBranchCode));

        Tuple result = queryFactory
                .select(r2Pay, r2Ded, r3Pay, r3Ded, r6Sum, r8, r10Pay, r10Ded)
                .from(q)
                .where(where)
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
                .otherwise(0L).sumAggregate();
        var prevPaymentSum = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y")).then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sumAggregate();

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
    // PayCommissionException2 — exception detail (drilldown)
    // ═══════════════════════════════════════════════════

    /**
     * 이전자금명세서 정산표 드릴다운 — 항목별 예외처리 상세 조회.
     * itemName에 따라 Pay_수수료_예외처리2의 조건이 달라짐:
     *   분담금반영       → contributionReflectionYn='Y' AND taxBaseYn='Y'
     *   분담금미반영     → contributionReflectionYn!='Y' AND taxBaseYn='Y'
     *   기공제세액       → previousPaymentDeductionYn='Y' AND taxBaseYn='Y' AND withholdingTaxDeductionYn='Y'
     *   기지급정산금     → previousPaymentDeductionYn='Y' AND taxBaseYn='Y'
     *   세후공제액       → taxBaseYn!='Y'
     */
    public List<PayCommissionException2> findExceptionDetailByItemName(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode,
            String itemName) {

        var q = payCommissionException2;
        BooleanBuilder where = new BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth))
                .and(checkException2HeadquartersCode(headquartersCode))
                .and(checkException2BranchCode(branchCode))
                .and(checkException2SubBranchCode(subBranchCode));

        switch (itemName) {
            case "분담금반영":
            case "분담금반영_지급":
            case "분담금반영_공제":
                where.and(q.contributionReflectionYn.eq("Y")).and(q.taxBaseYn.eq("Y"));
                break;
            case "분담금미반영":
            case "분담금미반영_지급":
            case "분담금미반영_공제":
                where.and(q.contributionReflectionYn.ne("Y")).and(q.taxBaseYn.eq("Y"));
                break;
            case "기공제_소득세_주민세":
                where.and(q.previousPaymentDeductionYn.eq("Y"))
                        .and(q.taxBaseYn.eq("Y"))
                        .and(q.withholdingTaxDeductionYn.eq("Y"));
                break;
            case "기지급정산금":
                where.and(q.previousPaymentDeductionYn.eq("Y")).and(q.taxBaseYn.eq("Y"));
                break;
            case "세후공제액":
                where.and(q.taxBaseYn.ne("Y"));
                break;
            default:
                // unknown item → return empty
                return List.of();
        }

        return queryFactory.selectFrom(q)
                .where(where)
                .orderBy(q.serialNumber.asc())
                .fetch();
    }

    /**
     * 보험사 급여 상세 — SP P_지사별_Pay금액 로직 재현.
     *
     * 1) SY_HRCODE에서 보험사코드 → 보험사명(STR_RELATION5) 조회
     * 2) Pay_증권번호별수수료에서 대상 증권번호 필터 (구분='정상', 조직필터)
     * 3) Pay_{보험사명} 테이블의 numeric 컬럼을 동적 UNPIVOT
     * 4) 초회: LEFT(계약일자,6)==업적년월, 유지: otherwise
     * 5) 예외처리 건 UNION
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> findInsurerDetailByCommissionName(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode,
            String partnerCompany) {

        // 1) 보험사코드 → 보험사명 조회
        String insurerNameSql = "SELECT LTRIM(RTRIM(STR_RELATION5)) FROM SY_HRCODE WITH (NOLOCK) "
                + "WHERE CL_CODE = 'IS01' AND CD_CODE = :code AND CD_CODE <> '*'";
        Object nameResult = em.createNativeQuery(insurerNameSql)
                .setParameter("code", partnerCompany)
                .getSingleResult();
        if (nameResult == null) {
            log.warn("[INSURER-DETAIL] 보험사코드 {} → 보험사명 매핑 없음", partnerCompany);
            return List.of();
        }
        String insurerName = nameResult.toString();
        String payTableName = "Pay_" + insurerName;
        log.info("[INSURER-DETAIL] {} → {} (table={})", partnerCompany, insurerName, payTableName);

        // 2) Pay_{보험사명} 테이블의 numeric 컬럼 조회 (SP와 동일한 필터)
        // native SQL의 Korean literal은 JDBC driver가 varchar로 전환하므로
        // 파라미터 바인딩 대신 SQL 리터럴 인라인 사용 (컬럼명은 DB에서 nvarchar로 반환되므로 OK)
        String colSql = "SELECT a.name FROM sys.columns a JOIN sysobjects b ON a.object_id = b.id "
                + "WHERE a.user_type_id = 108 AND b.name = '" + payTableName.replace("'", "''") + "' "
                + "AND a.name NOT IN (N'보험료',N'환산보험료',N'일련번호',N'합계',N'효율성적',N'DGAP') "
                + "AND a.name NOT LIKE N'지급용%' "
                + "ORDER BY a.column_id";
        @SuppressWarnings("unchecked")
        List<String> numericCols = ((List<Object>) em.createNativeQuery(colSql).getResultList())
                .stream().map(Object::toString).toList();

        if (numericCols.isEmpty()) {
            log.warn("[INSURER-DETAIL] {} 테이블에 numeric 컬럼 없음", payTableName);
            return List.of();
        }

        // 손보 테이블은 수금수수료 제외 (SP 로직)
        List<String> excludeSonbo = List.of("Pay_삼성화재","Pay_동부화재","Pay_롯데손보","Pay_메리츠화재",
                "Pay_한화손보","Pay_현대해상","Pay_흥국화재","Pay_KB손보","Pay_MG손보");
        List<String> filteredCols = new ArrayList<>(numericCols);
        if (excludeSonbo.contains(payTableName)) {
            filteredCols.remove("수금수수료");
        }
        log.info("[INSURER-DETAIL] numeric columns: {}", filteredCols);

        // 3) 단일 패스 집계 — EXISTS 서브쿼리로 대상 증권번호 필터
        StringBuilder orgFilter = new StringBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank()) {
            orgFilter.append("AND t.본부코드 LIKE '").append(headquartersCode).append("%' AND t.본부코드 <> '' ");
        }
        if (branchCode != null && !branchCode.isBlank()) {
            orgFilter.append("AND t.지사코드 LIKE '").append(branchCode).append("%' ");
        }
        if (subBranchCode != null && !subBranchCode.isBlank()) {
            orgFilter.append("AND t.지점코드 LIKE '").append(subBranchCode).append("%' ");
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT ");
        for (int i = 0; i < filteredCols.size(); i++) {
            String col = filteredCols.get(i);
            if (i > 0) sql.append(", ");
            sql.append("SUM(CASE WHEN LEFT(REPLACE(REPLACE(b.계약일자,'/',''),'-',''),6) = '")
               .append(performanceMonth).append("' THEN ISNULL(b.[").append(col).append("],0) ELSE 0 END), ");
            sql.append("SUM(CASE WHEN LEFT(REPLACE(REPLACE(b.계약일자,'/',''),'-',''),6) <> '")
               .append(performanceMonth).append("' THEN ISNULL(b.[").append(col).append("],0) ELSE 0 END)");
        }
        sql.append(" FROM [").append(payTableName).append("] b WITH (NOLOCK) ");
        sql.append("WHERE b.업적년월 = '").append(performanceMonth).append("' ");
        sql.append("AND EXISTS (SELECT 1 FROM Pay_증권번호별수수료 t WITH (NOLOCK) ");
        sql.append("WHERE t.업적년월 = '").append(performanceMonth).append("' ");
        sql.append("AND t.제휴사 = '").append(partnerCompany).append("' ");
        sql.append("AND t.구분 = N'정상' AND t.증권번호 = b.증권번호 ");
        sql.append(orgFilter).append(")");

        // 단일 행 결과 → Java에서 UNPIVOT
        @SuppressWarnings("unchecked")
        List<Object[]> mainRows = em.createNativeQuery(sql.toString()).getResultList();
        List<Map<String, Object>> result = new ArrayList<>();
        if (!mainRows.isEmpty()) {
            Object[] row = mainRows.get(0);
            for (int i = 0; i < filteredCols.size(); i++) {
                long first = row[i * 2] != null ? ((Number) row[i * 2]).longValue() : 0L;
                long maint = row[i * 2 + 1] != null ? ((Number) row[i * 2 + 1]).longValue() : 0L;
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("commissionName", filteredCols.get(i));
                m.put("firstCommission", first);
                m.put("maintenanceCommission", maint);
                m.put("total", first + maint);
                result.add(m);
            }
        }

        // 예외처리 별도 쿼리 — orgFilter를 재구성 (접두사 없는 버전)
        StringBuilder orgFilterExc = new StringBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank()) {
            orgFilterExc.append("AND 본부코드 LIKE '").append(headquartersCode).append("%' AND 본부코드 <> '' ");
        }
        if (branchCode != null && !branchCode.isBlank()) {
            orgFilterExc.append("AND 지사코드 LIKE '").append(branchCode).append("%' ");
        }
        if (subBranchCode != null && !subBranchCode.isBlank()) {
            orgFilterExc.append("AND 지점코드 LIKE '").append(subBranchCode).append("%' ");
        }
        String excSql = "SELECT ISNULL(SUM(지급액 - 공제액),0) "
                + "FROM Pay_수수료_예외처리2V WITH (NOLOCK) "
                + "WHERE 업적년월 = '" + performanceMonth + "' "
                + "AND 보험사명 = N'" + insurerName.replace("'", "''") + "' "
                + "AND 예외처리구분 = N'수입' "
                + "AND 분담금반영여부 NOT IN ('Y') AND 과표여부 = 'Y' "
                + "AND ISNULL(지급액,0) - ISNULL(공제액,0) <> 0 "
                + orgFilterExc;
        Object excResult = em.createNativeQuery(excSql).getSingleResult();
        long excAmount = excResult != null ? ((Number) excResult).longValue() : 0L;
        if (excAmount != 0L) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("commissionName", "예외처리");
            m.put("firstCommission", excAmount);
            m.put("maintenanceCommission", 0L);
            m.put("total", excAmount);
            result.add(m);
        }

        return result;
    }

    // ═══════════════════════════════════════════════════
    // Policy Detail with Insurer Columns (수수료 명세 상세)
    // ═══════════════════════════════════════════════════

    /**
     * 수수료 명세 상세 — Pay_{보험사명}을 기준 테이블로 사용, EXISTS로 조직필터.
     * SP P_지사별_Pay금액 (PayJungSanF_incomeDetail2_s) 로직 재현:
     *   FROM Pay_{보험사명} b  (모든 컬럼 보유: 계약자명,납입방법,상품명,보종 등)
     *   OUTER APPLY Pay_증권번호별수수료 t  (사원코드/지사코드/지점코드만 — Pay_보험사에 없음)
     *   EXISTS Pay_증권번호별수수료 (구분='정상' + 조직필터)
     *   초회/유지 = LEFT(계약일자,6) vs 업적년월
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> findPolicyDetailWithCommissions(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode,
            String partnerCompany, String firstMaintType) {

        // 1) 보험사코드 → 보험사명 조회
        String insurerNameSql = "SELECT LTRIM(RTRIM(STR_RELATION5)) FROM SY_HRCODE WITH (NOLOCK) "
                + "WHERE CL_CODE = 'IS01' AND CD_CODE = :code AND CD_CODE <> '*'";
        Object nameResult;
        try {
            nameResult = em.createNativeQuery(insurerNameSql)
                    .setParameter("code", partnerCompany)
                    .getSingleResult();
        } catch (Exception e) {
            log.warn("[POLICY-DETAIL] 보험사코드 {} → SY_HRCODE 조회 실패", partnerCompany);
            nameResult = null;
        }
        if (nameResult == null) {
            log.warn("[POLICY-DETAIL] 보험사코드 {} → 보험사명 매핑 없음, 기본 컬럼만 반환", partnerCompany);
            return findPolicyDetailBaseOnly(performanceMonth, headquartersCode, branchCode, subBranchCode, partnerCompany);
        }
        String insurerName = nameResult.toString();
        String payTableName = "Pay_" + insurerName;

        // 2) Pay_{보험사명} numeric columns (type=108=numeric, 보험료/환산보험료/일련번호 제외)
        String colSql = "SELECT a.name FROM sys.columns a JOIN sysobjects b ON a.object_id = b.id "
                + "WHERE a.user_type_id = 108 AND b.name = '" + payTableName.replace("'", "''") + "' "
                + "AND a.name NOT IN (N'보험료',N'환산보험료',N'일련번호') "
                + "ORDER BY a.column_id";
        List<String> numericCols;
        try {
            numericCols = ((List<Object>) em.createNativeQuery(colSql).getResultList())
                    .stream().map(Object::toString).toList();
        } catch (Exception e) {
            log.warn("[POLICY-DETAIL] {} 테이블 컬럼 조회 실패: {}", payTableName, e.getMessage());
            numericCols = List.of();
        }
        log.info("[POLICY-DETAIL] {} numeric columns: {}", payTableName, numericCols);

        // 3) Org filter (EXISTS 서브쿼리용)
        StringBuilder orgFilter = new StringBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank()) {
            orgFilter.append("AND ex.본부코드 LIKE '").append(headquartersCode.replace("'", "''")).append("%' AND ex.본부코드 <> '' ");
        }
        if (branchCode != null && !branchCode.isBlank()) {
            orgFilter.append("AND ex.지사코드 LIKE '").append(branchCode.replace("'", "''")).append("%' ");
        }
        if (subBranchCode != null && !subBranchCode.isBlank()) {
            orgFilter.append("AND ex.지점코드 LIKE '").append(subBranchCode.replace("'", "''")).append("%' ");
        }

        String pm = performanceMonth.replace("'", "''");
        String pc = partnerCompany.replace("'", "''");
        String ptSafe = payTableName.replace("'", "''");

        // 4) Build SQL: Pay_{보험사명} b 기준, OUTER APPLY로 사원코드/지사코드/지점코드만 보충
        StringBuilder sql = new StringBuilder();
        // base 27 columns
        sql.append("SELECT t.사원코드, t.지사코드, t.지점코드, ");
        sql.append("b.업적년월, b.증권번호, b.계약코드, b.일련번호, b.상태, b.납입회차, b.초회구분, ");
        sql.append("b.조직명, b.모집사원, b.수금사원, b.계약일자, b.계약자명, b.납입방법, b.상품명, b.보종, ");
        sql.append("b.보험료, b.환산보험료, b.최종납입일, ");
        sql.append("b.구분, b.상세구분, b.원장테이블명, b.비고, b.등록자, b.시스템일자");
        // dynamic numeric columns
        for (String col : numericCols) {
            sql.append(", ISNULL(b.[").append(col).append("],0)");
        }
        sql.append(" FROM [").append(ptSafe).append("] b WITH (NOLOCK) ");
        // OUTER APPLY: 사원코드/지사코드/지점코드 (Pay_보험사 테이블에 없는 조직 컬럼)
        sql.append("OUTER APPLY (SELECT TOP 1 사원코드, 지사코드, 지점코드 ");
        sql.append("FROM Pay_증권번호별수수료 WITH (NOLOCK) ");
        sql.append("WHERE 증권번호 = b.증권번호 AND 업적년월 = b.업적년월 AND 제휴사 = '").append(pc).append("' ");
        sql.append(") t ");
        // WHERE
        sql.append("WHERE b.업적년월 = '").append(pm).append("' ");
        // EXISTS: 조직필터 (구분='정상')
        sql.append("AND EXISTS (SELECT 1 FROM Pay_증권번호별수수료 ex WITH (NOLOCK) ");
        sql.append("WHERE ex.증권번호 = b.증권번호 AND ex.업적년월 = b.업적년월 ");
        sql.append("AND ex.제휴사 = '").append(pc).append("' AND ex.구분 = N'정상' ");
        sql.append(orgFilter).append(") ");
        // 초회/유지 필터: 계약일자 기준 (SP P_지사별_Pay금액 동일 로직)
        if ("유지".equals(firstMaintType)) {
            sql.append("AND LEFT(REPLACE(REPLACE(b.계약일자,'/',''),'-',''),6) <> '").append(pm).append("' ");
        } else if ("초회".equals(firstMaintType)) {
            sql.append("AND LEFT(REPLACE(REPLACE(b.계약일자,'/',''),'-',''),6) = '").append(pm).append("' ");
        }
        sql.append("ORDER BY t.사원코드, b.증권번호, b.일련번호");

        List<Object[]> rows = em.createNativeQuery(sql.toString()).getResultList();
        int baseCols = 27;
        List<Map<String, Object>> result = new ArrayList<>(rows.size());

        for (Object[] row : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("employeeCode", str(row[0]));         // t.사원코드
            m.put("branchCode", str(row[1]));             // t.지사코드
            m.put("subBranchCode", str(row[2]));          // t.지점코드
            m.put("performanceMonth", str(row[3]));       // b.업적년월
            m.put("policyNumber", str(row[4]));           // b.증권번호
            m.put("contractCode", str(row[5]));           // b.계약코드
            m.put("paymentInstallment", row[6]);          // b.일련번호 → UI "일련번호"
            m.put("status", str(row[7]));                 // b.상태
            m.put("monthStartType", row[8]);              // b.납입회차 → UI "납입회차" (합계=5127)
            m.put("detailType", str(row[9]));             // b.초회구분
            m.put("organizationName", str(row[10]));      // b.조직명
            m.put("recruitEmployee", str(row[11]));       // b.모집사원
            m.put("collectionEmployee", str(row[12]));    // b.수금사원
            m.put("contractDate", str(row[13]));          // b.계약일자
            m.put("contractorName", str(row[14]));        // b.계약자명
            m.put("paymentMethod", str(row[15]));         // b.납입방법
            m.put("productName", str(row[16]));           // b.상품명
            m.put("insuranceType", str(row[17]));         // b.보종
            m.put("premium", numLong(row[18]));           // b.보험료
            m.put("convertedPremium", numLong(row[19]));  // b.환산보험료
            m.put("lastPaymentDate", str(row[20]));       // b.최종납입일
            m.put("category", str(row[21]));              // b.구분
            m.put("detailCategory", str(row[22]));        // b.상세구분
            m.put("ledgerTableName", str(row[23]));       // b.원장테이블명
            m.put("remarks", str(row[24]));               // b.비고
            m.put("registrar", str(row[25]));             // b.등록자
            m.put("systemDate", row[26] != null ? row[26].toString() : ""); // b.시스템일자
            // dynamic numeric columns (효율성적, DGAP, 고객설계, ...)
            for (int i = 0; i < numericCols.size(); i++) {
                m.put(numericCols.get(i), numLong(row[baseCols + i]));
            }
            result.add(m);
        }
        log.info("[POLICY-DETAIL] {} {} 건 조회", payTableName, result.size());
        return result;
    }

    /** 보험사명 매핑 실패 시 Pay_증권번호별수수료 기본 컬럼만 반환 */
    private List<Map<String, Object>> findPolicyDetailBaseOnly(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode,
            String partnerCompany) {
        StringBuilder orgFilter = new StringBuilder();
        if (headquartersCode != null && !headquartersCode.isBlank())
            orgFilter.append("AND 본부코드 LIKE '").append(headquartersCode.replace("'", "''")).append("%' AND 본부코드 <> '' ");
        if (branchCode != null && !branchCode.isBlank())
            orgFilter.append("AND 지사코드 LIKE '").append(branchCode.replace("'", "''")).append("%' ");
        if (subBranchCode != null && !subBranchCode.isBlank())
            orgFilter.append("AND 지점코드 LIKE '").append(subBranchCode.replace("'", "''")).append("%' ");

        String sql = "SELECT 사원코드, 지사코드, 지점코드, 업적년월, 증권번호, 계약코드, "
                + "납입회차, 상태, 월초구분, 상세구분, 조직명, 모집사원, 수금사원, "
                + "계약일자, 계약자명, 납입방법, 상품명, 보종, 보험료, 환산보험료, "
                + "최종납입일, 구분, 비고, 등록자, 시스템일자 "
                + "FROM Pay_증권번호별수수료 WITH (NOLOCK) "
                + "WHERE 업적년월 = '" + performanceMonth.replace("'", "''") + "' "
                + "AND 제휴사 = '" + partnerCompany.replace("'", "''") + "' "
                + orgFilter
                + "ORDER BY 사원코드, 증권번호";
        @SuppressWarnings("unchecked")
        List<Object[]> rows = em.createNativeQuery(sql).getResultList();
        List<Map<String, Object>> result = new ArrayList<>(rows.size());
        for (Object[] row : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("employeeCode", str(row[0])); m.put("branchCode", str(row[1]));
            m.put("subBranchCode", str(row[2])); m.put("performanceMonth", str(row[3]));
            m.put("policyNumber", str(row[4])); m.put("contractCode", str(row[5]));
            m.put("paymentInstallment", row[6]); m.put("status", str(row[7]));
            m.put("monthStartType", str(row[8])); m.put("detailType", str(row[9]));
            m.put("organizationName", str(row[10])); m.put("recruitEmployee", str(row[11]));
            m.put("collectionEmployee", str(row[12])); m.put("contractDate", str(row[13]));
            m.put("contractorName", str(row[14])); m.put("paymentMethod", str(row[15]));
            m.put("productName", str(row[16])); m.put("insuranceType", str(row[17]));
            m.put("premium", numLong(row[18])); m.put("convertedPremium", numLong(row[19]));
            m.put("lastPaymentDate", str(row[20])); m.put("category", str(row[21]));
            m.put("remarks", str(row[22])); m.put("registrar", str(row[23]));
            m.put("systemDate", row[24] != null ? row[24].toString() : "");
            m.put("detailCategory", str(row[9])); m.put("ledgerTableName", "");
            result.add(m);
        }
        return result;
    }

    private String str(Object o) { return o != null ? o.toString().trim() : ""; }
    private long numLong(Object o) { return o != null ? ((Number) o).longValue() : 0L; }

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
                .select(unrecoveredMaster.employeeCode, unrecoveredMaster.refundAmount.coalesce(0L).sumAggregate())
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

    // ── Pay_증권번호별수수료 (PayPolicyNumberCommission) 용 ──

    /** 본부코드 정확 매칭 */
    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isBlank())
                ? payPolicyNumberCommission.headquartersCode.eq(headquartersCode) : null;
    }

    /** 지사코드 정확 매칭 */
    private BooleanExpression checkBranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isBlank())
                ? payPolicyNumberCommission.branchCode.eq(branchCode) : null;
    }

    /** 지점코드 정확 매칭 */
    private BooleanExpression checkSubBranchCode(String subBranchCode) {
        return (subBranchCode != null && !subBranchCode.isBlank())
                ? payPolicyNumberCommission.subBranchCode.eq(subBranchCode) : null;
    }

    // ── Pay_수수료_예외처리2 (PayCommissionException2) 용 ──

    private BooleanExpression checkException2HeadquartersCode(String headquartersCode) {
        return (headquartersCode != null && !headquartersCode.isBlank())
                ? payCommissionException2.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkException2BranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isBlank())
                ? payCommissionException2.branchCode.eq(branchCode) : null;
    }

    private BooleanExpression checkException2SubBranchCode(String subBranchCode) {
        return (subBranchCode != null && !subBranchCode.isBlank())
                ? payCommissionException2.subBranchCode.eq(subBranchCode) : null;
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
