package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingStoreMaster.syClosingStoreMaster;

@Repository
public class SyClosingStoreMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public SyClosingStoreMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ── Search Methods ──

    /** 마감점포마스터 조회 — null이면 전체, performanceMonth 넣으면 해당 월도만 */
    public List<SyClosingStoreMaster> search(String performanceMonth) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth));
        return queryFactory.selectFrom(syClosingStoreMaster)
                .where(conditions).fetch();
    }

    /** MAX(업적년월) — 최신 마감 월도 */
    public Optional<String> findLatestPerformanceMonth() {
        String result = queryFactory.select(syClosingStoreMaster.performanceMonth.max())
                .from(syClosingStoreMaster)
                .fetchOne();
        return Optional.ofNullable(result);
    }

    // ── BooleanExpression (private, null → 조건 무시) ──

    /** 업적년월 = ? */
    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null
                ? syClosingStoreMaster.performanceMonth.eq(performanceMonth) : null;
    }
}
