package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskOMOChJJContract.riskOMOChJJContract;

@Repository
public class RiskOMOChJJContractQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskOMOChJJContractQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskOMOChJJContract> search(String performanceMonth, String category, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            builder.and(riskOMOChJJContract.performanceMonth.eq(performanceMonth));
        }
        if (category != null && !category.isEmpty()) {
            builder.and(riskOMOChJJContract.category.eq(category));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskOMOChJJContract.employeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskOMOChJJContract)
                .where(builder)
                .fetch();
    }
}
