package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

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

    public List<RiskGGSanctionRegistrationManagement> findAll() {
        return queryFactory.selectFrom(riskGGSanctionRegistrationManagement).fetch();
    }

    public Optional<RiskGGSanctionRegistrationManagement> findById(Integer serialNumber) {
        return Optional.ofNullable(em.find(RiskGGSanctionRegistrationManagement.class, serialNumber));
    }

    @Transactional
    public RiskGGSanctionRegistrationManagement save(RiskGGSanctionRegistrationManagement entity) {
        return em.merge(entity);
    }

    public List<RiskGGSanctionRegistrationManagement> search(String employeeCode,
            String sanctionCategory, String startDate, String endDate) {
        BooleanBuilder builder = new BooleanBuilder();

        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskGGSanctionRegistrationManagement.relatedEmployeeCode.eq(employeeCode));
        }
        if (sanctionCategory != null && !sanctionCategory.isEmpty()) {
            builder.and(riskGGSanctionRegistrationManagement.sanctionCategory.eq(sanctionCategory));
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(riskGGSanctionRegistrationManagement.receptionDate.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(riskGGSanctionRegistrationManagement.receptionDate.loe(endDate));
        }

        return queryFactory.selectFrom(riskGGSanctionRegistrationManagement)
                .where(builder)
                .fetch();
    }
}
