package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionNumberManagement.collectionNumberManagement;

@Slf4j
@Repository
public class CollectionNumberManagementQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionNumberManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CollectionNumberManagement> findByPerformanceMonth(String performanceMonth) {
        return queryFactory
                .selectFrom(collectionNumberManagement)
                .where(collectionNumberManagement.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<CollectionNumberManagement> findAll() {
        return queryFactory
                .selectFrom(collectionNumberManagement)
                .fetch();
    }
}
