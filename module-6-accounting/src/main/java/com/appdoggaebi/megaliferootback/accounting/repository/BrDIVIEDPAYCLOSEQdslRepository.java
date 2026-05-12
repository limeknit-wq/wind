package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVIEDPAYCLOSE;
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

    public Optional<BrDIVIEDPAYCLOSE> findByPayYymm(String payYymm) {
        BrDIVIEDPAYCLOSE result = queryFactory.selectFrom(brDIVIEDPAYCLOSE)
                .where(brDIVIEDPAYCLOSE.payYymm.eq(payYymm))
                .fetchOne();
        return Optional.ofNullable(result);
    }

}
