package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcMonthlyGoal;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcMonthlyGoal.fcMonthlyGoal;

@Repository
public class FcMonthlyGoalQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcMonthlyGoalQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcMonthlyGoal save(FcMonthlyGoal g) {
        if (g.getId() == null) { em.persist(g); return g; }
        return em.merge(g);
    }

    /** UNIQUE(사원, 월) — 단건 lookup. */
    public Optional<FcMonthlyGoal> findByEmployeeAndMonth(String employeeCode, String targetMonth) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcMonthlyGoal)
                .where(
                        fcMonthlyGoal.employeeCode.eq(employeeCode),
                        fcMonthlyGoal.targetMonth.eq(targetMonth)
                )
                .fetchOne());
    }
}
