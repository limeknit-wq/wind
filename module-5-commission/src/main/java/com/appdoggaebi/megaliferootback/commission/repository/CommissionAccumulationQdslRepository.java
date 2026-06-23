package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulation;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulation.commissionAccumulation;

@Repository
public class CommissionAccumulationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionAccumulationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조건을 동적 BooleanExpression으로 처리
     *
     * @param accumulationDateEq  적립일자 = (exact match, null이면 무시)
     * @param accumulationDateLoe 적립일자 <= (누적 조회, null이면 무시)
     * @param startDate           기간 시작 (between, endDate와 함께 사용)
     * @param endDate             기간 종료 (between, startDate와 함께 사용)
     * @param employeeCode        사원코드 (null이면 무시)
     * @param accumulationType    적립구분 (null이면 무시)
     * @param headquartersCode    본부코드 (null이면 무시)
     * @param latestPerEmployee   true이면 사원별 최신행만 반환 (DB 서브쿼리)
     */
    public List<CommissionAccumulation> search(
            String accumulationDateEq,
            String accumulationDateLoe,
            String startDate,
            String endDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode,
            boolean latestPerEmployee) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(commissionAccumulation.amount.ne(0))  // SP 뷰: 금액 <> 0
                .and(checkAccumulationDateEq(accumulationDateEq))
                .and(checkAccumulationDateLoe(accumulationDateLoe))
                .and(checkAccumulationDateBetween(startDate, endDate))
                .and(checkEmployeeCode(employeeCode))
                .and(checkAccumulationType(accumulationType))
                .and(checkHeadquartersCode(headquartersCode));

        if (latestPerEmployee && accumulationDateLoe != null) {
            QCommissionAccumulation sub = new QCommissionAccumulation("sub");
            conditions.and(commissionAccumulation.accumulationDate.eq(
                    JPAExpressions.select(sub.accumulationDate.max())
                            .from(sub)
                            .where(sub.employeeCode.eq(commissionAccumulation.employeeCode),
                                   sub.accumulationDate.loe(accumulationDateLoe))
            ));
        }

        return queryFactory.selectFrom(commissionAccumulation)
                .where(conditions).fetch();
    }

    // ── 설계사별현황 enrichment: 당월적립액 ──

    /**
     * 당월적립액: 적립일자 BETWEEN YYYYMM01~YYYYMM31 → GROUP BY 사원코드 SUM(금액)
     */
    public Map<String, Long> sumMonthlyAccumulationByEmployee(String performanceMonth) {
        String dateFrom = performanceMonth + "01";
        String dateTo = performanceMonth + "31";
        List<Tuple> rows = queryFactory
                .select(commissionAccumulation.employeeCode,
                        commissionAccumulation.amount.sumAggregate())
                .from(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.between(dateFrom, dateTo))
                .groupBy(commissionAccumulation.employeeCode)
                .fetch();
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            String emp = t.get(commissionAccumulation.employeeCode);
            Integer sum = t.get(1, Integer.class);
            if (emp != null && sum != null) {
                result.put(emp, sum.longValue());
            }
        }
        return result;
    }

    // ── private null-safe checks ──

    private BooleanExpression checkAccumulationDateEq(String accumulationDate) {
        return accumulationDate != null ? commissionAccumulation.accumulationDate.eq(accumulationDate) : null;
    }

    private BooleanExpression checkAccumulationDateLoe(String accumulationDate) {
        return accumulationDate != null ? commissionAccumulation.accumulationDate.loe(accumulationDate) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? commissionAccumulation.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkAccumulationType(String accumulationType) {
        return accumulationType != null ? commissionAccumulation.accumulationType.eq(accumulationType) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? commissionAccumulation.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkAccumulationDateBetween(String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return commissionAccumulation.accumulationDate.between(startDate, endDate);
        }
        return null;
    }
}
