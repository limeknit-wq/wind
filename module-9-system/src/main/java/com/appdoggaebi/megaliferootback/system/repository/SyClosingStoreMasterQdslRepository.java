package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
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

    /** BFS용 경량 프로젝션 — (storeCode, directStoreCode, useYn)만 조회.
     *  시작년월 <= 업적년월 조건으로 미래 시점에 생성된 점포를 제외한다.
     *  (MegaNet의 F_ORG_TopDown_과거시점조직연동 함수와 동일한 동작) */
    public List<String[]> searchStoreHierarchy(String performanceMonth) {
        BooleanBuilder where = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth));
        // 시작년월이 조회 월도 이후인 점포는 해당 시점에 아직 미존재
        if (performanceMonth != null) {
            where.and(syClosingStoreMaster.colUnnamed3.isNull()
                    .or(syClosingStoreMaster.colUnnamed3.loe(performanceMonth)));
        }
        List<Tuple> tuples = queryFactory.select(
                        syClosingStoreMaster.storeCode,
                        syClosingStoreMaster.directStoreCode,
                        syClosingStoreMaster.useYn)
                .from(syClosingStoreMaster)
                .where(where)
                .fetch();
        List<String[]> result = new ArrayList<>(tuples.size());
        for (Tuple t : tuples) {
            result.add(new String[]{
                    t.get(syClosingStoreMaster.storeCode),
                    t.get(syClosingStoreMaster.directStoreCode),
                    t.get(syClosingStoreMaster.useYn)
            });
        }
        return result;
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
