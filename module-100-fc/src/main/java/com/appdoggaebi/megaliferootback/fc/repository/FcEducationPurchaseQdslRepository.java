package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcEducationPurchase;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcEducationPurchase.fcEducationPurchase;

@Repository
public class FcEducationPurchaseQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcEducationPurchaseQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcEducationPurchase save(FcEducationPurchase purchase) {
        if (purchase.getId() == null) { em.persist(purchase); return purchase; }
        return em.merge(purchase);
    }

    public Optional<FcEducationPurchase> findById(Long id) {
        return Optional.ofNullable(em.find(FcEducationPurchase.class, id));
    }

    /** UNIQUE(담당자, 상품) 중복 구매 확인. */
    public Optional<FcEducationPurchase> findByOwnerAndProduct(String managerEmployeeCode, Long productId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcEducationPurchase)
                .where(
                        fcEducationPurchase.managerEmployeeCode.eq(managerEmployeeCode),
                        fcEducationPurchase.educationProductId.eq(productId)
                )
                .fetchOne());
    }

    /** 내 강의실 — 구매일시 DESC. */
    public List<FcEducationPurchase> findAllByOwner(String managerEmployeeCode) {
        return queryFactory
                .selectFrom(fcEducationPurchase)
                .where(fcEducationPurchase.managerEmployeeCode.eq(managerEmployeeCode))
                .orderBy(fcEducationPurchase.purchasedAt.desc(), fcEducationPurchase.id.desc())
                .fetch();
    }
}
