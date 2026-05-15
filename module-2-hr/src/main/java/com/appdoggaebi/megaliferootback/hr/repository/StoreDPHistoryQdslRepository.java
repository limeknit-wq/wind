package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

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
        return queryFactory.selectFrom(storeDPHistory)
            .where(storeDPHistory.storeCode.eq(storeCode))
            .orderBy(storeDPHistory.serialNumber.asc())
            .fetch();
    }
}
