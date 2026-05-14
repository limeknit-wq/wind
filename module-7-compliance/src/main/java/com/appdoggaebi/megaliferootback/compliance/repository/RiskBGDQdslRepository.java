package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskBGD.riskBGD;

@Repository
public class RiskBGDQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskBGDQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskBGD> search(String baseMonth, String progressStatus, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskBGD.baseMonth.eq(baseMonth));
        }
        if (progressStatus != null && !progressStatus.isEmpty()) {
            builder.and(riskBGD.progressStatus.eq(progressStatus));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskBGD.relatedEmployeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskBGD)
                .where(builder)
                .fetch();
    }
}
