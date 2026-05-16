package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.QSyStoreInfoChangeHistory;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyStoreInfoChangeHistory;
import com.querydsl.jpa.impl.JPAQueryFactory;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@RequiredArgsConstructor
public class SyStoreInfoChangeHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final QSyStoreInfoChangeHistory entity = QSyStoreInfoChangeHistory.syStoreInfoChangeHistory;

    public List<SyStoreInfoChangeHistory> findByStoreCode(String storeCode) {
        return queryFactory.selectFrom(entity)
                .where(entity.storeCode.eq(storeCode))
                .orderBy(entity.changeDateValue.desc(), entity.serialNumber.desc())
                .fetch();
    }
}
