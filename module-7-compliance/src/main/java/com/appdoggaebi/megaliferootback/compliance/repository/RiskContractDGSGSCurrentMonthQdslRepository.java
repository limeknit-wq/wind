package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskContractDGSGSCurrentMonth.riskContractDGSGSCurrentMonth;

@Repository
public class RiskContractDGSGSCurrentMonthQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskContractDGSGSCurrentMonthQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskContractDGSGSCurrentMonth> search(String baseMonth, String employeeCode,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskContractDGSGSCurrentMonth)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskContractDGSGSCurrentMonth.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskContractDGSGSCurrentMonth.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskContractDGSGSCurrentMonth.relatedEmployeeCode.in(codes) : null;
    }
}
