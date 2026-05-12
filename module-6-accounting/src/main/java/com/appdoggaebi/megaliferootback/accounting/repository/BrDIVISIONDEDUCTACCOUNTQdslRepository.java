package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONDEDUCTACCOUNT;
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

    public List<BrDIVISIONDEDUCTACCOUNT> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(brDIVISIONDEDUCTACCOUNT)
                .where(brDIVISIONDEDUCTACCOUNT.accyymm.eq(accyymm))
                .fetch();
    }

    public List<BrDIVISIONDEDUCTACCOUNT> findByAccyymmAndCdDivision(String accyymm, String cdDivision) {
        return queryFactory.selectFrom(brDIVISIONDEDUCTACCOUNT)
                .where(brDIVISIONDEDUCTACCOUNT.accyymm.eq(accyymm),
                       brDIVISIONDEDUCTACCOUNT.cdDivision.eq(cdDivision))
                .fetch();
    }

}
