package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcEducationProgress;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcEducationProgress.fcEducationProgress;

@Repository
public class FcEducationProgressQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcEducationProgressQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcEducationProgress save(FcEducationProgress progress) {
        if (progress.getId() == null) { em.persist(progress); return progress; }
        return em.merge(progress);
    }

    public List<FcEducationProgress> findByPurchaseId(Long purchaseId) {
        return queryFactory
                .selectFrom(fcEducationProgress)
                .where(fcEducationProgress.purchaseId.eq(purchaseId))
                .fetch();
    }

    public Optional<FcEducationProgress> findByPurchaseAndLesson(Long purchaseId, Long lessonId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcEducationProgress)
                .where(
                        fcEducationProgress.purchaseId.eq(purchaseId),
                        fcEducationProgress.educationLessonId.eq(lessonId)
                )
                .fetchOne());
    }

    public long countCompletedByPurchaseId(Long purchaseId) {
        Long n = queryFactory.select(fcEducationProgress.count())
                .from(fcEducationProgress)
                .where(
                        fcEducationProgress.purchaseId.eq(purchaseId),
                        fcEducationProgress.completedYn.eq("T")
                )
                .fetchOne();
        return n == null ? 0L : n;
    }
}
