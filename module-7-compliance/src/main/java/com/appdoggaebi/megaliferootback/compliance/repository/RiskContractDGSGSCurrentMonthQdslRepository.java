package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskContractDGSGSCurrentMonth.riskContractDGSGSCurrentMonth;

@Repository
public class RiskContractDGSGSCurrentMonthQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskContractDGSGSCurrentMonthQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskContractDGSGSCurrentMonth> search(String baseMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskContractDGSGSCurrentMonth.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskContractDGSGSCurrentMonth.relatedEmployeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskContractDGSGSCurrentMonth)
                .where(builder)
                .fetch();
    }
}
