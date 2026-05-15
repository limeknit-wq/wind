package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationGSS;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QHJDeclarationGSS.hJDeclarationGSS;

@Repository
public class HJDeclarationGSSQdslRepository {

    private final JPAQueryFactory queryFactory;

    public HJDeclarationGSSQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<HJDeclarationGSS> search(String confirmedMonth, String storeCode, String startDate, String endDate) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkConfirmedMonth(confirmedMonth))
                .and(checkStoreCode(storeCode))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate));
        return queryFactory.selectFrom(hJDeclarationGSS)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkConfirmedMonth(String confirmedMonth) {
        return (confirmedMonth != null && !confirmedMonth.isEmpty()) ? hJDeclarationGSS.colUnnamed.eq(confirmedMonth) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? hJDeclarationGSS.storeCode.eq(storeCode) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? hJDeclarationGSS.writeDate.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? hJDeclarationGSS.writeDate.loe(endDate) : null;
    }
}
