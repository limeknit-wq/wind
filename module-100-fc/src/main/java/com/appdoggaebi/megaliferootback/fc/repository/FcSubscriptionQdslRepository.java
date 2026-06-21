package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSubscription;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcSubscription.fcSubscription;

@Repository
public class FcSubscriptionQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcSubscriptionQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcSubscription save(FcSubscription e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    /**
     * 본인의 현재 활성 구독 1건 (상태='활성' AND 만료일시 >= now).
     * 여러 건이면 만료일시가 가장 늦은(가장 길게 유효한) 행 반환.
     */
    public Optional<FcSubscription> findActive(String managerEmployeeCode, LocalDateTime now) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcSubscription)
                .where(
                        fcSubscription.managerEmployeeCode.eq(managerEmployeeCode),
                        fcSubscription.status.eq(FcSubscription.STATUS_ACTIVE),
                        fcSubscription.expiresAt.gt(now)
                )
                .orderBy(fcSubscription.expiresAt.desc())
                .fetchFirst());
    }
}
