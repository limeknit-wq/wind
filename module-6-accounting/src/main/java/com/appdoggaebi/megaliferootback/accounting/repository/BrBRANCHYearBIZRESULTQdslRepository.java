package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHYearBIZRESULT;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBrBRANCHYearBIZRESULT.brBRANCHYearBIZRESULT;

@Repository
public class BrBRANCHYearBIZRESULTQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BrBRANCHYearBIZRESULTQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BrBRANCHYearBIZRESULT> search(String accyyyy, String cdBranch) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyyyy(accyyyy))
                .and(checkCdBranch(cdBranch));
        return queryFactory.selectFrom(brBRANCHYearBIZRESULT)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyyyy(String accyyyy) {
        return accyyyy != null ? brBRANCHYearBIZRESULT.accyyyy.eq(accyyyy) : null;
    }

    private BooleanExpression checkCdBranch(String cdBranch) {
        return (cdBranch != null && !cdBranch.isEmpty()) ? brBRANCHYearBIZRESULT.cdBranch.eq(cdBranch) : null;
    }
}
