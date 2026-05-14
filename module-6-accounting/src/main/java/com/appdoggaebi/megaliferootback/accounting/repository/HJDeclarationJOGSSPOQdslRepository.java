package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationJOGSSPO;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QHJDeclarationJOGSSPO.hJDeclarationJOGSSPO;

@Repository
public class HJDeclarationJOGSSPOQdslRepository {

    private final JPAQueryFactory queryFactory;

    public HJDeclarationJOGSSPOQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<HJDeclarationJOGSSPO> findWithFilters(
            String confirmedMonth, String storeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (confirmedMonth != null && !confirmedMonth.isEmpty()) {
            builder.and(hJDeclarationJOGSSPO.colUnnamed.eq(confirmedMonth));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(hJDeclarationJOGSSPO.storeCode.eq(storeCode));
        }

        return queryFactory.selectFrom(hJDeclarationJOGSSPO)
                .where(builder)
                .fetch();
    }
}
