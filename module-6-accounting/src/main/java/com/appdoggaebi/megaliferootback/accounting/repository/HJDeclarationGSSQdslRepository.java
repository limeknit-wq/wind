package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationGSS;
import com.querydsl.core.BooleanBuilder;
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

    public List<HJDeclarationGSS> findByConfirmedMonth(String confirmedMonth) {
        return queryFactory.selectFrom(hJDeclarationGSS)
                .where(hJDeclarationGSS.colUnnamed.eq(confirmedMonth))
                .fetch();
    }

    public List<HJDeclarationGSS> findByConfirmedMonthAndStoreCode(String confirmedMonth, String storeCode) {
        return queryFactory.selectFrom(hJDeclarationGSS)
                .where(hJDeclarationGSS.colUnnamed.eq(confirmedMonth),
                       hJDeclarationGSS.storeCode.eq(storeCode))
                .fetch();
    }

    public List<HJDeclarationGSS> findByConfirmedMonthWithDateRange(String confirmedMonth, String startDate, String endDate) {
        BooleanBuilder builder = new BooleanBuilder();

        builder.and(hJDeclarationGSS.colUnnamed.eq(confirmedMonth));

        if (startDate != null && !startDate.isEmpty()) {
            builder.and(hJDeclarationGSS.writeDate.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(hJDeclarationGSS.writeDate.loe(endDate));
        }

        return queryFactory.selectFrom(hJDeclarationGSS)
                .where(builder)
                .fetch();
    }
}
