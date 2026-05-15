package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    /**
     * 배서 목록 조회 (필터 조건 적용)
     */
    public List<AutoEndorsement> search(
            String receiptDateFrom, String receiptDateTo,
            String insuranceCompanyCode, String endorsementType) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkReceiptDateFrom(receiptDateFrom))
                .and(checkReceiptDateTo(receiptDateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkEndorsementType(endorsementType));

        return queryFactory.selectFrom(autoEndorsement)
                .where(conditions)
                .orderBy(autoEndorsement.DateValue.desc())
                .fetch();
    }

    // --- private null-safe check methods ---

    private BooleanExpression checkReceiptDateFrom(String from) {
        return (from != null && !from.isEmpty()) ? autoEndorsement.DateValue.goe(from) : null;
    }

    private BooleanExpression checkReceiptDateTo(String to) {
        return (to != null && !to.isEmpty()) ? autoEndorsement.DateValue.loe(to) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String code) {
        return (code != null && !code.isEmpty()) ? autoEndorsement.insuranceCompanyCode.eq(code) : null;
    }

    private BooleanExpression checkEndorsementType(String type) {
        return (type != null && !type.isEmpty()) ? autoEndorsement.endorsementType.eq(type) : null;
    }
}
