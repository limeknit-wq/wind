package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskImperfectSales;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskImperfectSales.riskImperfectSales;

@Repository
public class RiskImperfectSalesQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskImperfectSalesQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskImperfectSales> search(String employeeCode, String insuranceCompanyCode,
            String imperfectType, String imperfectStatus, String startDate, String endDate, String keyword,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkImperfectType(imperfectType))
                .and(checkImperfectStatus(imperfectStatus))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkKeyword(keyword))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskImperfectSales)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskImperfectSales.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) ? riskImperfectSales.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkImperfectType(String imperfectType) {
        return (imperfectType != null && !imperfectType.isEmpty()) ? riskImperfectSales.Code.eq(imperfectType) : null;
    }

    private BooleanExpression checkImperfectStatus(String imperfectStatus) {
        return (imperfectStatus != null && !imperfectStatus.isEmpty()) ? riskImperfectSales.remarks.eq(imperfectStatus) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? riskImperfectSales.processDate.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? riskImperfectSales.processDate.loe(endDate) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? riskImperfectSales.relatedEmployeeCode.in(codes) : null;
    }

    private BooleanExpression checkKeyword(String keyword) {
        if (keyword == null || keyword.isEmpty()) return null;
        return riskImperfectSales.relatedEmployeeCode.containsIgnoreCase(keyword)
                .or(riskImperfectSales.policyNumber.containsIgnoreCase(keyword));
    }
}
