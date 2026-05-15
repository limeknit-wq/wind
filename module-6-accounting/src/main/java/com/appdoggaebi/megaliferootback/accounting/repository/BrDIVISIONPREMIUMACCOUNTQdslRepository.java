package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONPREMIUMACCOUNT;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBrDIVISIONPREMIUMACCOUNT.brDIVISIONPREMIUMACCOUNT;

@Repository
public class BrDIVISIONPREMIUMACCOUNTQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BrDIVISIONPREMIUMACCOUNTQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BrDIVISIONPREMIUMACCOUNT> search(String accyymm, String cdDivision) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm))
                .and(checkCdDivision(cdDivision));
        return queryFactory.selectFrom(brDIVISIONPREMIUMACCOUNT)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return accyymm != null ? brDIVISIONPREMIUMACCOUNT.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdDivision(String cdDivision) {
        return (cdDivision != null && !cdDivision.isEmpty()) ? brDIVISIONPREMIUMACCOUNT.cdDivision.eq(cdDivision) : null;
    }
}
