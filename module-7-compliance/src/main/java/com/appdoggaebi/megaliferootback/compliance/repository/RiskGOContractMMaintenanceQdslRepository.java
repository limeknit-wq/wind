package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskGOContractMMaintenance.riskGOContractMMaintenance;

@Repository
public class RiskGOContractMMaintenanceQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskGOContractMMaintenanceQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskGOContractMMaintenance> search(String baseMonth, String progressStatus, String employeeCode,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkProgressStatus(progressStatus))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskGOContractMMaintenance)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskGOContractMMaintenance.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkProgressStatus(String progressStatus) {
        return (progressStatus != null && !progressStatus.isEmpty()) ? riskGOContractMMaintenance.progressStatus.eq(progressStatus) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskGOContractMMaintenance.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskGOContractMMaintenance.relatedEmployeeCode.in(codes) : null;
    }
}
