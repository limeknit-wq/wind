package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement.collectionNumberManagement;

@Repository
public class CollectionNumberManagementQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionNumberManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 증번관리 조회 — null 파라미터는 조건에서 제외 (null=전체)
     */
    public List<CollectionNumberManagement> search(String performanceMonth) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth));
        return queryFactory.selectFrom(collectionNumberManagement)
                .where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isBlank())
                ? collectionNumberManagement.performanceMonth.eq(performanceMonth) : null;
    }
}
