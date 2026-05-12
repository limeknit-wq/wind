package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHDEDUCT;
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

    public List<BrBRANCHDEDUCT> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(brBRANCHDEDUCT)
                .where(brBRANCHDEDUCT.accyymm.eq(accyymm))
                .fetch();
    }

    public List<BrBRANCHDEDUCT> findByAccyymmAndCdDept(String accyymm, String cdDept) {
        return queryFactory.selectFrom(brBRANCHDEDUCT)
                .where(brBRANCHDEDUCT.accyymm.eq(accyymm),
                       brBRANCHDEDUCT.cdDept.eq(cdDept))
                .fetch();
    }

}
