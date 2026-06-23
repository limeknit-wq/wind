package com.appdoggaebi.megaliferootback.commission.repository;

import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.Expression;
import com.querydsl.core.Tuple;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import static com.appdoggaebi.megaliferootback.common.testEntity.QTestCommissionGMaintenancePaymentOUploadSichaek.testCommissionGMaintenancePaymentOUploadSichaek;

/**
 * TEST_수수료기유지지급액업로드_시책 — 조직별 GROUP BY 조회
 */
@Slf4j
@Repository
public class SichaekUploadQdslRepository {

    private final JPAQueryFactory queryFactory;

    public SichaekUploadQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 시책 조직별 요약 (GROUP BY 마감월, 수금사원코드)
     *
     * @param closingFrom    마감월 시작 (YYYYMM)
     * @param closingTo      마감월 종료 (YYYYMM, nullable → closingFrom과 동일)
     * @param employeeCodes  조직필터로 조회된 사원코드 Set (null이면 조직필터 미적용)
     * @param employeeCode   특정 사원코드 필터 (nullable)
     */
    public List<Map<String, Object>> searchOrgSummary(
            String closingFrom, String closingTo,
            Set<String> employeeCodes, String employeeCode) {

        var e = testCommissionGMaintenancePaymentOUploadSichaek;

        BooleanBuilder builder = new BooleanBuilder();

        // 마감월 BETWEEN
        if (closingFrom != null && !closingFrom.isBlank()) {
            String to = (closingTo != null && !closingTo.isBlank()) ? closingTo : closingFrom;
            builder.and(e.closing.goe(closingFrom));
            builder.and(e.closing.loe(to));
        }

        // 조직필터 (사원코드 IN)
        if (employeeCodes != null && !employeeCodes.isEmpty()) {
            // MSSQL IN절 2100 제한 → 2000씩 청크
            if (employeeCodes.size() <= 2000) {
                builder.and(e.collectionEmployeeCode.in(employeeCodes));
            }
            // 2000 초과 시 Java에서 후처리 (아래 로직에서 처리)
        }

        // 특정 사원코드
        if (employeeCode != null && !employeeCode.isBlank()) {
            builder.and(e.collectionEmployeeCode.eq(employeeCode));
        }

        // GROUP BY 컬럼 + 집계 컬럼
        Expression<?>[] selections = new Expression<?>[10];
        selections[0] = e.closing;
        selections[1] = e.collectionEmployeeCode;
        selections[2] = e.closing.count();                           // 건수
        selections[3] = e.premium.sumAggregate().coalesce(0);                 // 보험료
        selections[4] = e.convertedPremium.sumAggregate().coalesce(0);        // 환산보험료
        selections[5] = e.paidCommission.sumAggregate().coalesce(0L);         // 지급수수료
        selections[6] = e.businessUnitCodeCommission.sumAggregate().coalesce(0L); // 사업단장수수료
        selections[7] = e.branchManagerCommission.sumAggregate().coalesce(0L); // 지사장수수료
        selections[8] = e.subBranchCodeCommission.sumAggregate().coalesce(0L); // 지점장수수료
        selections[9] = e.teamCommission.sumAggregate().coalesce(0L);         // 팀장수수료

        boolean needJavaFilter = employeeCodes != null && employeeCodes.size() > 2000;

        var query = queryFactory.select(selections)
                .from(e)
                .where(builder)
                .groupBy(e.closing, e.collectionEmployeeCode)
                .orderBy(e.closing.asc(), e.collectionEmployeeCode.asc());

        List<Tuple> tuples = query.fetch();

        List<Map<String, Object>> result = new ArrayList<>();
        for (Tuple t : tuples) {
            String empCode = t.get(1, String.class);

            // 2000 초과 청크 대응: Java 필터
            if (needJavaFilter && !employeeCodes.contains(empCode)) {
                continue;
            }

            Map<String, Object> m = new LinkedHashMap<>();
            m.put("performanceMonth", t.get(0, String.class));
            m.put("employeeCode", empCode);
            m.put("count", t.get(2, Long.class));
            m.put("premiumSum", t.get(3, Integer.class));
            m.put("convertedPremiumSum", t.get(4, Integer.class));
            m.put("paidCommissionSum", t.get(5, Long.class));
            m.put("buCommissionSum", t.get(6, Long.class));
            m.put("branchCommissionSum", t.get(7, Long.class));
            m.put("subBranchCommissionSum", t.get(8, Long.class));
            m.put("teamCommissionSum", t.get(9, Long.class));
            result.add(m);
        }

        return result;
    }
}
