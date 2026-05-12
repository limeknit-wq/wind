package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHYearBIZRESULT;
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

    public List<BrBRANCHYearBIZRESULT> findByAccyyyy(String accyyyy) {
        return queryFactory.selectFrom(brBRANCHYearBIZRESULT)
                .where(brBRANCHYearBIZRESULT.accyyyy.eq(accyyyy))
                .fetch();
    }

    public List<BrBRANCHYearBIZRESULT> findByAccyyyyAndCdBranch(String accyyyy, String cdBranch) {
        return queryFactory.selectFrom(brBRANCHYearBIZRESULT)
                .where(brBRANCHYearBIZRESULT.accyyyy.eq(accyyyy),
                       brBRANCHYearBIZRESULT.cdBranch.eq(cdBranch))
                .fetch();
    }

}
