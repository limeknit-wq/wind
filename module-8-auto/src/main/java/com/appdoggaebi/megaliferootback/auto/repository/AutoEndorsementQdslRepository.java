package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoEndorsement.autoEndorsement;

@Slf4j
@Repository
public class AutoEndorsementQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public AutoEndorsementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== Search ========================

    public List<AutoEndorsement> search(
            String insuranceCompanyCode, String endorsementType,
            String dateFrom, String dateTo) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkEndorsementType(endorsementType))
                .and(checkDateValueGoe(dateFrom))
                .and(checkDateValueLoe(dateTo));

        return queryFactory.selectFrom(autoEndorsement)
                .where(conditions)
                .orderBy(autoEndorsement.DateValue.desc())
                .fetch();
    }

    public List<AutoEndorsement> findByContractNumber(Long contractNumber) {
        if (contractNumber == null) return List.of();
        return queryFactory.selectFrom(autoEndorsement)
                .where(checkContractNumber(contractNumber))
                .fetch();
    }

    // ======================== CRUD ========================

    public AutoEndorsement save(AutoEndorsement entity) {
        return em.merge(entity);
    }

    // ======================== BooleanExpression ========================

    private BooleanExpression checkContractNumber(Long value) {
        return value != null ? autoEndorsement.contractNumber.eq(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? autoEndorsement.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkEndorsementType(String value) {
        return StringUtils.hasText(value) ? autoEndorsement.endorsementType.eq(value) : null;
    }

    private BooleanExpression checkDateValueGoe(String value) {
        return StringUtils.hasText(value) ? autoEndorsement.DateValue.goe(value) : null;
    }

    private BooleanExpression checkDateValueLoe(String value) {
        return StringUtils.hasText(value) ? autoEndorsement.DateValue.loe(value) : null;
    }
}
