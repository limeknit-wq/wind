package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskSanctionReviewOOJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskSanctionReviewOOJ.riskSanctionReviewOOJ;

@Repository
public class RiskSanctionReviewOOJQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskSanctionReviewOOJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskSanctionReviewOOJ> search(String baseMonth, String standardYear) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkStandardYear(standardYear));
        return queryFactory.selectFrom(riskSanctionReviewOOJ)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskSanctionReviewOOJ.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkStandardYear(String standardYear) {
        return (standardYear != null && !standardYear.isEmpty()) ? riskSanctionReviewOOJ.standardYear.eq(standardYear) : null;
    }
}
