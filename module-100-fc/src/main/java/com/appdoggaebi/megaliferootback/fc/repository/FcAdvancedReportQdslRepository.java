package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcAdvancedReport;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcAdvancedReport.fcAdvancedReport;

@Repository
public class FcAdvancedReportQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcAdvancedReportQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcAdvancedReport save(FcAdvancedReport e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    public java.util.Optional<FcAdvancedReport> findById(Long id) {
        return java.util.Optional.ofNullable(em.find(FcAdvancedReport.class, id));
    }

    /** 본인 + 설문토큰. 동일 토큰은 UNIQUE 보장. */
    public Optional<FcAdvancedReport> findOwnedByToken(String managerEmployeeCode, String surveyToken) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcAdvancedReport)
                .where(
                        fcAdvancedReport.managerEmployeeCode.eq(managerEmployeeCode),
                        fcAdvancedReport.surveyToken.eq(surveyToken)
                )
                .fetchOne());
    }
}
