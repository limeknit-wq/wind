package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreDPHistory.storeDPHistory;

@Slf4j
@Repository
public class StoreDPHistoryQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreDPHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreDPHistory> findByStoreCodeOrderBySerialNumberAsc(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptyList();
        return queryFactory.selectFrom(storeDPHistory)
            .where(checkStoreCode(storeCode))
            .orderBy(storeDPHistory.serialNumber.asc())
            .fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkStoreCode(String value) {
        return StringUtils.hasText(value) ? storeDPHistory.storeCode.eq(value) : null;
    }
}
