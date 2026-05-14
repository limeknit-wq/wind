package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskImperfectSales.riskImperfectSales;

@Repository
public class RiskImperfectSalesQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskImperfectSalesQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskImperfectSales> search(String employeeCode, String insuranceCompanyCode,
            String imperfectType, String imperfectStatus, String startDate, String endDate, String keyword) {
        BooleanBuilder builder = new BooleanBuilder();

        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskImperfectSales.relatedEmployeeCode.eq(employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(riskImperfectSales.insuranceCompanyCode.eq(insuranceCompanyCode));
        }
        if (imperfectType != null && !imperfectType.isEmpty()) {
            builder.and(riskImperfectSales.Code.eq(imperfectType));
        }
        if (imperfectStatus != null && !imperfectStatus.isEmpty()) {
            builder.and(riskImperfectSales.remarks.eq(imperfectStatus));
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(riskImperfectSales.processDate.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(riskImperfectSales.processDate.loe(endDate));
        }
        if (keyword != null && !keyword.isEmpty()) {
            builder.and(
                riskImperfectSales.relatedEmployeeCode.containsIgnoreCase(keyword)
                .or(riskImperfectSales.policyNumber.containsIgnoreCase(keyword))
            );
        }

        return queryFactory.selectFrom(riskImperfectSales)
                .where(builder)
                .fetch();
    }
}
