package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.ClosingMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QClosingMaster.closingMaster;

@Repository
public class ClosingMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ClosingMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<ClosingMaster> search(String closingMonth, String headquartersCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkClosingMonth(closingMonth))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(closingMaster)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkClosingMonth(String closingMonth) {
        return closingMonth != null ? closingMaster.closingMonth.eq(closingMonth) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? closingMaster.headquartersCode.eq(headquartersCode) : null;
    }
}
