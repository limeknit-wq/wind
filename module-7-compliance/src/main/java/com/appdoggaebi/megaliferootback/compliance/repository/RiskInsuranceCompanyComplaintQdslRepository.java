package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class RiskInsuranceCompanyComplaintQdslRepository {

    private final EntityManager em;
    private final JPAQueryFactory queryFactory;

    public RiskInsuranceCompanyComplaintQdslRepository(EntityManager em) {
        this.em = em;
        this.queryFactory = new JPAQueryFactory(em);
    }

    @Transactional
    public RiskInsuranceCompanyComplaint save(RiskInsuranceCompanyComplaint entity) {
        return em.merge(entity);
    }
}
