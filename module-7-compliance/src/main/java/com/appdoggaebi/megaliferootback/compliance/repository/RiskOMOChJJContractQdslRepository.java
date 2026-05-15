package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskOMOChJJContract.riskOMOChJJContract;

@Repository
public class RiskOMOChJJContractQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskOMOChJJContractQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskOMOChJJContract> search(String performanceMonth, String category, String employeeCode,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkCategory(category))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskOMOChJJContract)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? riskOMOChJJContract.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkCategory(String category) {
        return (category != null && !category.isEmpty()) ? riskOMOChJJContract.category.eq(category) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskOMOChJJContract.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskOMOChJJContract.employeeCode.in(codes) : null;
    }
}
