package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCart;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCart.fcCart;

@Repository
public class FcCartQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcCartQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcCart save(FcCart cart) {
        if (cart.getId() == null) { em.persist(cart); return cart; }
        return em.merge(cart);
    }

    public void delete(FcCart cart) {
        em.remove(em.contains(cart) ? cart : em.merge(cart));
    }

    public Optional<FcCart> findById(Long id) {
        return Optional.ofNullable(em.find(FcCart.class, id));
    }

    /** UNIQUE 조합으로 기존 라인 찾기 (upsert 합산용). */
    public Optional<FcCart> findByOwnerProduct(String managerEmployeeCode, String productType,
                                               String productKey, String regionGroup) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcCart)
                .where(
                        fcCart.managerEmployeeCode.eq(managerEmployeeCode),
                        fcCart.productType.eq(productType),
                        fcCart.productKey.eq(productKey),
                        fcCart.regionGroup.eq(regionGroup == null || regionGroup.isBlank() ? "ALL" : regionGroup)
                )
                .fetchOne());
    }

    /** 본인 카트 라인 전체 (최신순). */
    public List<FcCart> findAllByOwner(String managerEmployeeCode) {
        return queryFactory
                .selectFrom(fcCart)
                .where(fcCart.managerEmployeeCode.eq(managerEmployeeCode))
                .orderBy(fcCart.registeredAt.desc(), fcCart.id.desc())
                .fetch();
    }

    /** 다중 ID 일괄 삭제 (격리: 본인 라인만). 삭제된 개수 반환. */
    public long deleteByIdsForOwner(List<Long> ids, String managerEmployeeCode) {
        if (ids == null || ids.isEmpty()) return 0;
        return queryFactory.delete(fcCart)
                .where(fcCart.id.in(ids), fcCart.managerEmployeeCode.eq(managerEmployeeCode))
                .execute();
    }
}
