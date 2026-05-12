package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QCollectionInfo.collectionInfo;

@Slf4j
@Repository
public class CollectionInfoQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionInfoQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 납입이력 조회 (보험사코드 + 증권번호 필터)
     */
    public List<CollectionInfo> findByInsuranceCompanyAndPolicyNumber(
            String insuranceCompany, String policyNumber) {
        BooleanBuilder where = new BooleanBuilder();
        if (StringUtils.hasText(insuranceCompany)) {
            where.and(collectionInfo.insuranceCompany.eq(insuranceCompany));
        }
        if (StringUtils.hasText(policyNumber)) {
            where.and(collectionInfo.policyNumber.eq(policyNumber));
        }
        return queryFactory.selectFrom(collectionInfo).where(where).fetch();
    }
}
