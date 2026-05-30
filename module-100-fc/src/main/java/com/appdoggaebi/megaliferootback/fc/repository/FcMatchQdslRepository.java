package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMatch;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcMatch.fcMatch;

/** FC_영업궁합 — 담당자×일자 UNIQUE 단건 lookup + upsert. */
@Repository
public class FcMatchQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcMatchQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcMatch save(FcMatch m) {
        if (m.getId() == null) { em.persist(m); return m; }
        return em.merge(m);
    }

    public Optional<FcMatch> findByManagerAndDate(String managerEmployeeCode, String createdDate) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcMatch)
                .where(
                        fcMatch.managerEmployeeCode.eq(managerEmployeeCode),
                        fcMatch.createdDate.eq(createdDate)
                )
                .fetchOne());
    }

    public Optional<FcMatch> findById(Long id) {
        return Optional.ofNullable(em.find(FcMatch.class, id));
    }
}
