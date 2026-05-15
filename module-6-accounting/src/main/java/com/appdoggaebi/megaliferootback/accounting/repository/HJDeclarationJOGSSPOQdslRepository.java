package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationJOGSSPO;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<HJDeclarationJOGSSPO> search(String confirmedMonth, String storeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkConfirmedMonth(confirmedMonth))
                .and(checkStoreCode(storeCode));
        return queryFactory.selectFrom(hJDeclarationJOGSSPO)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkConfirmedMonth(String confirmedMonth) {
        return (confirmedMonth != null && !confirmedMonth.isEmpty()) ? hJDeclarationJOGSSPO.colUnnamed.eq(confirmedMonth) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? hJDeclarationJOGSSPO.storeCode.eq(storeCode) : null;
    }
}
