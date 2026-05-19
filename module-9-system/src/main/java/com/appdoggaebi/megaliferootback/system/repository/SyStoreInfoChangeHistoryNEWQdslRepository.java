package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.QSyStoreInfoChangeHistoryNEW;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyStoreInfoChangeHistoryNEW;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class SyStoreInfoChangeHistoryNEWQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final QSyStoreInfoChangeHistoryNEW entity = QSyStoreInfoChangeHistoryNEW.syStoreInfoChangeHistoryNEW;

    public SyStoreInfoChangeHistoryNEWQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<SyStoreInfoChangeHistoryNEW> findByStoreCode(String storeCode) {
        return queryFactory.selectFrom(entity)
                .where(entity.storeCode.eq(storeCode))
                .orderBy(entity.changeDateValue.desc(), entity.serialNumber.desc())
                .fetch();
    }
}
