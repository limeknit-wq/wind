package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreChangeHistory.storeChangeHistory;

@Slf4j
@Repository
public class StoreChangeHistoryQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreChangeHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreChangeHistory> findByStoreCodeOrderByColUnnamedAsc(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptyList();
        return queryFactory.selectFrom(storeChangeHistory)
            .where(checkStoreCode(storeCode))
            .orderBy(storeChangeHistory.colUnnamed.asc())
            .fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkStoreCode(String value) {
        return StringUtils.hasText(value) ? storeChangeHistory.storeCode.eq(value) : null;
    }
}
