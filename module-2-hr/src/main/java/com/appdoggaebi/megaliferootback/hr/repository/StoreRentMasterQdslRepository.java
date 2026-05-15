package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreRentMaster;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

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

    /**
     * Search with org filter (storeCode IN descendantCodes) + date range.
     */
    public List<StoreRentMaster> search(Set<String> descendantCodes, String startDate, String endDate) {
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

        builder.and(checkContractStartDateGoe(startDate));
        builder.and(checkContractEndDateLoe(endDate));

        return queryFactory.selectFrom(e).where(builder).fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkContractStartDateGoe(String value) {
        return StringUtils.hasText(value) ? storeRentMaster.contractStartDate.goe(value) : null;
    }

    private BooleanExpression checkContractEndDateLoe(String value) {
        return StringUtils.hasText(value) ? storeRentMaster.contractEndDate.loe(value) : null;
    }
}
