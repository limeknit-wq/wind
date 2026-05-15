package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVIEDPAYCLOSE;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBrDIVIEDPAYCLOSE.brDIVIEDPAYCLOSE;

@Repository
public class BrDIVIEDPAYCLOSEQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BrDIVIEDPAYCLOSEQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public Optional<BrDIVIEDPAYCLOSE> search(String payYymm) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayYymm(payYymm));
        BrDIVIEDPAYCLOSE result = queryFactory.selectFrom(brDIVIEDPAYCLOSE)
                .where(conditions)
                .fetchOne();
        return Optional.ofNullable(result);
    }

    private BooleanExpression checkPayYymm(String payYymm) {
        return payYymm != null ? brDIVIEDPAYCLOSE.payYymm.eq(payYymm) : null;
    }
}
