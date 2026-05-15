package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskDOContractJStatistics;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskDOContractJStatistics.riskDOContractJStatistics;

@Repository
public class RiskDOContractJStatisticsQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskDOContractJStatisticsQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskDOContractJStatistics> search(String baseMonth, String progressStatus,
            String employeeCode, String category, Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkProgressStatus(progressStatus))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCategory(category))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskDOContractJStatistics)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskDOContractJStatistics.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkProgressStatus(String progressStatus) {
        return (progressStatus != null && !progressStatus.isEmpty()) ? riskDOContractJStatistics.progressStatus.eq(progressStatus) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskDOContractJStatistics.collectionEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkCategory(String category) {
        return (category != null && !category.isEmpty()) ? riskDOContractJStatistics.category.equalsIgnoreCase(category) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskDOContractJStatistics.collectionEmployeeCode.in(codes) : null;
    }
}
