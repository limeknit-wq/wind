package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiFPPREMIUMTRANSFER.fiFPPREMIUMTRANSFER;

@Repository
public class FiFPPREMIUMTRANSFERQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiFPPREMIUMTRANSFERQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiFPPREMIUMTRANSFER> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(fiFPPREMIUMTRANSFER.accyymm.eq(accyymm))
                .fetch();
    }

    public List<FiFPPREMIUMTRANSFER> findByAccyymmAndCdDept(String accyymm, String cdDept) {
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(fiFPPREMIUMTRANSFER.accyymm.eq(accyymm),
                       fiFPPREMIUMTRANSFER.cdDept.eq(cdDept))
                .fetch();
    }

    public List<FiFPPREMIUMTRANSFER> findByAccyymmAndNoEmp(String accyymm, String noEmp) {
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(fiFPPREMIUMTRANSFER.accyymm.eq(accyymm),
                       fiFPPREMIUMTRANSFER.noEmp.eq(noEmp))
                .fetch();
    }

    public List<FiFPPREMIUMTRANSFER> findByNoEmp(String noEmp) {
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(fiFPPREMIUMTRANSFER.noEmp.eq(noEmp))
                .fetch();
    }

    public List<FiFPPREMIUMTRANSFER> findByAccyymmAndYnSend(String accyymm, String ynSend) {
        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(fiFPPREMIUMTRANSFER.accyymm.eq(accyymm),
                       fiFPPREMIUMTRANSFER.ynSend.eq(ynSend))
                .fetch();
    }

    public List<FiFPPREMIUMTRANSFER> findByAccyymmWithFilters(String accyymm, String cdDept, String noEmp, String ynSend) {
        BooleanBuilder builder = new BooleanBuilder();

        if (accyymm != null && !accyymm.isEmpty()) {
            builder.and(fiFPPREMIUMTRANSFER.accyymm.eq(accyymm));
        }
        if (cdDept != null && !cdDept.isEmpty()) {
            builder.and(fiFPPREMIUMTRANSFER.cdDept.eq(cdDept));
        }
        if (noEmp != null && !noEmp.isEmpty()) {
            builder.and(fiFPPREMIUMTRANSFER.noEmp.eq(noEmp));
        }
        if (ynSend != null && !ynSend.isEmpty()) {
            builder.and(fiFPPREMIUMTRANSFER.ynSend.eq(ynSend));
        }

        return queryFactory.selectFrom(fiFPPREMIUMTRANSFER)
                .where(builder)
                .fetch();
    }
}
