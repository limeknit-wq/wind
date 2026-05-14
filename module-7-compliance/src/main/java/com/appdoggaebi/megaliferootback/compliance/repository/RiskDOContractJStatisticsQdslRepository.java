package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskDOContractJStatistics;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskDOContractJStatistics.riskDOContractJStatistics;

@Repository
public class RiskDOContractJStatisticsQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskDOContractJStatisticsQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskDOContractJStatistics> search(String baseMonth, String progressStatus,
            String employeeCode, String category) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskDOContractJStatistics.baseMonth.eq(baseMonth));
        }
        if (progressStatus != null && !progressStatus.isEmpty()) {
            builder.and(riskDOContractJStatistics.progressStatus.eq(progressStatus));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskDOContractJStatistics.collectionEmployeeCode.eq(employeeCode));
        }
        if (category != null && !category.isEmpty()) {
            builder.and(riskDOContractJStatistics.category.equalsIgnoreCase(category));
        }

        return queryFactory.selectFrom(riskDOContractJStatistics)
                .where(builder)
                .fetch();
    }
}
