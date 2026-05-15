package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoBGGJ.autoBGGJ;

@Slf4j
@Repository
public class AutoBGGJQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public AutoBGGJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== Search ========================

    public List<AutoBGGJ> search(String vehicleNumber, String insuredName, String collectionEmployeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkVehicleNumber(vehicleNumber))
                .and(checkInsuredNameContains(insuredName))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode));

        return queryFactory.selectFrom(autoBGGJ)
                .where(conditions)
                .fetch();
    }

    // ======================== CRUD ========================

    public List<AutoBGGJ> findAll() {
        return queryFactory.selectFrom(autoBGGJ).fetch();
    }

    public AutoBGGJ save(AutoBGGJ entity) {
        return em.merge(entity);
    }

    // ======================== BooleanExpression ========================

    private BooleanExpression checkVehicleNumber(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.vehicleNumber.eq(value) : null;
    }

    private BooleanExpression checkInsuredNameContains(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.insuredName.contains(value) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.collectionEmployeeCode.eq(value) : null;
    }
}
