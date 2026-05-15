package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHDEDUCT;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBrBRANCHDEDUCT.brBRANCHDEDUCT;

@Repository
public class BrBRANCHDEDUCTQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BrBRANCHDEDUCTQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BrBRANCHDEDUCT> search(String accyymm, String cdDept) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm))
                .and(checkCdDept(cdDept));
        return queryFactory.selectFrom(brBRANCHDEDUCT)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return accyymm != null ? brBRANCHDEDUCT.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdDept(String cdDept) {
        return (cdDept != null && !cdDept.isEmpty()) ? brBRANCHDEDUCT.cdDept.eq(cdDept) : null;
    }
}
