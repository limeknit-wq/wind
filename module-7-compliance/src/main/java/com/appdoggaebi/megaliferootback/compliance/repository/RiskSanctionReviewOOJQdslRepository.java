package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskSanctionReviewOOJ;
import com.querydsl.core.BooleanBuilder;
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
        BooleanBuilder builder = new BooleanBuilder();
        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskSanctionReviewOOJ.baseMonth.eq(baseMonth));
        }
        if (standardYear != null && !standardYear.isEmpty()) {
            builder.and(riskSanctionReviewOOJ.standardYear.eq(standardYear));
        }
        return queryFactory.selectFrom(riskSanctionReviewOOJ).where(builder).fetch();
    }
}
