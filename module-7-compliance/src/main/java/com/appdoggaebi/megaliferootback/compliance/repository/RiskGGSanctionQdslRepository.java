package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskGGSanctionRegistrationManagement.riskGGSanctionRegistrationManagement;

@Repository
public class RiskGGSanctionQdslRepository {

    private final EntityManager em;
    private final JPAQueryFactory queryFactory;

    public RiskGGSanctionQdslRepository(EntityManager em) {
        this.em = em;
        this.queryFactory = new JPAQueryFactory(em);
    }

    public Optional<RiskGGSanctionRegistrationManagement> findById(Integer serialNumber) {
        return Optional.ofNullable(em.find(RiskGGSanctionRegistrationManagement.class, serialNumber));
    }

    @Transactional
    public RiskGGSanctionRegistrationManagement save(RiskGGSanctionRegistrationManagement entity) {
        return em.merge(entity);
    }

    public List<RiskGGSanctionRegistrationManagement> search(String employeeCode,
            String sanctionCategory, String startDate, String endDate,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkSanctionCategory(sanctionCategory))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskGGSanctionRegistrationManagement)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty())
                ? riskGGSanctionRegistrationManagement.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkSanctionCategory(String sanctionCategory) {
        return (sanctionCategory != null && !sanctionCategory.isEmpty())
                ? riskGGSanctionRegistrationManagement.sanctionCategory.eq(sanctionCategory) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty())
                ? riskGGSanctionRegistrationManagement.receptionDate.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty())
                ? riskGGSanctionRegistrationManagement.receptionDate.loe(endDate) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? riskGGSanctionRegistrationManagement.relatedEmployeeCode.in(codes) : null;
    }
}
