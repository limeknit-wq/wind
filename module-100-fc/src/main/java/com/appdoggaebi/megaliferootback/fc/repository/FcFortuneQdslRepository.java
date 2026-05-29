package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFortune;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcFortune.fcFortune;

@Repository
public class FcFortuneQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcFortuneQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcFortune save(FcFortune f) {
        if (f.getId() == null) { em.persist(f); return f; }
        return em.merge(f);
    }

    /** UNIQUE(사원, 날짜). 단건 lookup. */
    public Optional<FcFortune> findByEmployeeAndDate(String employeeCode, String fortuneDate) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcFortune)
                .where(
                        fcFortune.employeeCode.eq(employeeCode),
                        fcFortune.fortuneDate.eq(fortuneDate)
                )
                .fetchOne());
    }

    public Optional<FcFortune> findById(Long id) {
        return Optional.ofNullable(em.find(FcFortune.class, id));
    }
}
