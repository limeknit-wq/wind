package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONPREMIUMACCOUNT;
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

    public List<BrDIVISIONPREMIUMACCOUNT> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(brDIVISIONPREMIUMACCOUNT)
                .where(brDIVISIONPREMIUMACCOUNT.accyymm.eq(accyymm))
                .fetch();
    }

    public List<BrDIVISIONPREMIUMACCOUNT> findByAccyymmAndCdDivision(String accyymm, String cdDivision) {
        return queryFactory.selectFrom(brDIVISIONPREMIUMACCOUNT)
                .where(brDIVISIONPREMIUMACCOUNT.accyymm.eq(accyymm),
                       brDIVISIONPREMIUMACCOUNT.cdDivision.eq(cdDivision))
                .fetch();
    }
}
