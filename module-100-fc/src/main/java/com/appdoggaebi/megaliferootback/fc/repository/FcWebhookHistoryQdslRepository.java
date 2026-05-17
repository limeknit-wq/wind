package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcWebhookHistory;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcWebhookHistory.fcWebhookHistory;

@Repository
public class FcWebhookHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcWebhookHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcWebhookHistory save(FcWebhookHistory history) {
        if (history.getId() == null) {
            em.persist(history);
            return history;
        }
        return em.merge(history);
    }

    public boolean existsByTransmissionId(String transmissionId) {
        Integer one = queryFactory.selectOne()
                .from(fcWebhookHistory)
                .where(fcWebhookHistory.transmissionId.eq(transmissionId))
                .fetchFirst();
        return one != null;
    }
}
