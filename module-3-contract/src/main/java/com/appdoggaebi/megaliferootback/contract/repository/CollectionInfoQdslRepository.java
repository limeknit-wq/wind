package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionInfo.collectionInfo;

@Repository
public class CollectionInfoQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionInfoQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 납입이력 조회 — null 파라미터는 조건에서 제외
     */
    public List<CollectionInfo> search(String insuranceCompany, String policyNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompany(insuranceCompany))
                .and(checkPolicyNumber(policyNumber));
        return queryFactory.selectFrom(collectionInfo).where(conditions).fetch();
    }

    /// ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkInsuranceCompany(String insuranceCompany) {
        return (insuranceCompany != null && !insuranceCompany.isBlank())
                ? collectionInfo.insuranceCompany.eq(insuranceCompany) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? collectionInfo.policyNumber.eq(policyNumber) : null;
    }
}
