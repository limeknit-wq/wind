package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoEndorsement.autoEndorsement;

@Repository
public class AutoEndorsementQdslRepository {

    private final JPAQueryFactory queryFactory;

    public AutoEndorsementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<AutoEndorsement> findWithFilters(
            String receiptDateFrom, String receiptDateTo,
            String insuranceCompanyCode, String paymentType) {

        BooleanBuilder builder = new BooleanBuilder();

        if (receiptDateFrom != null && !receiptDateFrom.isEmpty()) {
            builder.and(autoEndorsement.DateValue.goe(receiptDateFrom));
        }
        if (receiptDateTo != null && !receiptDateTo.isEmpty()) {
            builder.and(autoEndorsement.DateValue.loe(receiptDateTo));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(autoEndorsement.insuranceCompanyCode.eq(insuranceCompanyCode));
        }
        if (paymentType != null && !paymentType.isEmpty()) {
            builder.and(autoEndorsement.endorsementType.eq(paymentType));
        }

        return queryFactory.selectFrom(autoEndorsement)
                .where(builder)
                .orderBy(autoEndorsement.DateValue.desc())
                .fetch();
    }
}
