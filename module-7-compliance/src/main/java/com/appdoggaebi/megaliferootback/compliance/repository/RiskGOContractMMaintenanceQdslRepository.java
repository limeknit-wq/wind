package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskGOContractMMaintenance.riskGOContractMMaintenance;

@Repository
public class RiskGOContractMMaintenanceQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskGOContractMMaintenanceQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskGOContractMMaintenance> search(String baseMonth, String progressStatus, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskGOContractMMaintenance.baseMonth.eq(baseMonth));
        }
        if (progressStatus != null && !progressStatus.isEmpty()) {
            builder.and(riskGOContractMMaintenance.progressStatus.eq(progressStatus));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskGOContractMMaintenance.relatedEmployeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskGOContractMMaintenance)
                .where(builder)
                .fetch();
    }
}
