package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreRentMaster;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreRentMaster.storeRentMaster;

@Slf4j
@Repository
public class StoreRentMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreRentMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreRentMaster> findAll() {
        return queryFactory.selectFrom(storeRentMaster)
            .fetch();
    }

    /**
     * Search with org filter (storeCode IN descendantCodes) + date range.
     */
    public List<StoreRentMaster> searchAll(Set<String> descendantCodes, String startDate, String endDate) {
        var builder = new com.querydsl.core.BooleanBuilder();
        var e = storeRentMaster;

        if (descendantCodes != null && !descendantCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(descendantCodes);
            var orBuilder = new com.querydsl.core.BooleanBuilder();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                orBuilder.or(e.storeCode.in(chunk));
            }
            builder.and(orBuilder);
        }

        if (startDate != null && !startDate.isEmpty()) builder.and(e.contractStartDate.goe(startDate));
        if (endDate != null && !endDate.isEmpty()) builder.and(e.contractEndDate.loe(endDate));

        return queryFactory.selectFrom(e).where(builder).fetch();
    }
}
