package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONDEDUCTACCOUNT;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBrDIVISIONDEDUCTACCOUNT.brDIVISIONDEDUCTACCOUNT;

@Repository
public class BrDIVISIONDEDUCTACCOUNTQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BrDIVISIONDEDUCTACCOUNTQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BrDIVISIONDEDUCTACCOUNT> search(String accyymm, String cdDivision) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm))
                .and(checkCdDivision(cdDivision));
        return queryFactory.selectFrom(brDIVISIONDEDUCTACCOUNT)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return accyymm != null ? brDIVISIONDEDUCTACCOUNT.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdDivision(String cdDivision) {
        return (cdDivision != null && !cdDivision.isEmpty()) ? brDIVISIONDEDUCTACCOUNT.cdDivision.eq(cdDivision) : null;
    }
}
