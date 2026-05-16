package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.QSyStoreInfoChangeHistory;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyStoreInfoChangeHistory;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class SyStoreInfoChangeHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final QSyStoreInfoChangeHistory entity = QSyStoreInfoChangeHistory.syStoreInfoChangeHistory;

    public SyStoreInfoChangeHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<SyStoreInfoChangeHistory> findByStoreCode(String storeCode) {
        return queryFactory.selectFrom(entity)
                .where(entity.storeCode.eq(storeCode))
                .orderBy(entity.changeDateValue.desc(), entity.serialNumber.desc())
                .fetch();
    }
}
