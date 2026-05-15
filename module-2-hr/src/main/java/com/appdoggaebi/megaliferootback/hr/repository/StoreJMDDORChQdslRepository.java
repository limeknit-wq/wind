package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreJMDDORCh;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreJMDDORCh.storeJMDDORCh;

@Slf4j
@Repository
public class StoreJMDDORChQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreJMDDORChQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreJMDDORCh> findByStoreCodeIn(Collection<String> storeCodes) {
        if (storeCodes == null || storeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(storeCodes);
        List<StoreJMDDORCh> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(
                queryFactory.selectFrom(storeJMDDORCh)
                    .where(storeJMDDORCh.storeCode.in(chunk))
                    .fetch()
            );
        }
        return result;
    }

    public List<StoreJMDDORCh> findByStoreCode(String storeCode) {
        return queryFactory.selectFrom(storeJMDDORCh)
            .where(storeJMDDORCh.storeCode.eq(storeCode))
            .fetch();
    }
}
