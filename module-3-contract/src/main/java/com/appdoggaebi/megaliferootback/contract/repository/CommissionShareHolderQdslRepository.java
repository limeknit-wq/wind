package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.Collections;
import java.util.List;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionShareHolder.commissionShareHolder;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 수수료공유자(쉐어현황) QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
 */
@Slf4j
@Repository
public class CommissionShareHolderQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionShareHolderQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 쉐어현황 전체 조회 — null 파라미터는 조건에서 제외
     * 조직필터: orgStoreCodes(BFS 하위 점포코드) + latestMonth → DB 서브쿼리 1회
     */
    public List<CommissionShareHolder> searchAll(
            String employeeCode,
            Collection<String> orgStoreCodes, String latestMonth) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode));

        // 사원코드 단건 지정
        if (employeeCode != null && !employeeCode.isBlank()) {
            List<CommissionShareHolder> result = queryFactory
                    .selectFrom(commissionShareHolder)
                    .where(base)
                    .fetch();
            log.info("[PERF-SHARE-QDsl] 단건조회({}): {}ms, {}건",
                    employeeCode, System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // 조직필터 없음
        if (orgStoreCodes == null || orgStoreCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // 조직 필터: 서브쿼리 방식
        base.and(commissionShareHolder.employeeCode.in(
                JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                        .from(syClosingEmployeeMaster)
                        .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))
        ));

        List<CommissionShareHolder> result = queryFactory
                .selectFrom(commissionShareHolder)
                .where(base)
                .fetch();
        log.info("[PERF-SHARE-QDsl] search(서브쿼리): {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes.size(), result.size());
        return result;
    }

    /**
     * 계약코드로 쉐어현황 조회 — null 파라미터는 조건에서 제외
     */
    public List<CommissionShareHolder> search(Integer contractCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkContractCode(contractCode));
        return queryFactory.selectFrom(commissionShareHolder).where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isBlank())
                ? commissionShareHolder.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkContractCode(Integer contractCode) {
        return contractCode != null
                ? commissionShareHolder.contractCode.eq(contractCode) : null;
    }
}
