package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulationMegaF;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulationMegaF.commissionAccumulationMegaF;

/**
 * 수수료적립_메가에프 QueryDSL Repository
 * SP 정합: 수수료적립V 뷰 = 수수료적립 UNION ALL 수수료적립_메가에프
 */
@Repository
public class CommissionAccumulationMegaFQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionAccumulationMegaFQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionAccumulationMegaF> search(
            String accumulationDateLoe,
            String employeeCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(commissionAccumulationMegaF.amount.ne(0L));  // SP 뷰: 금액 <> 0
        if (accumulationDateLoe != null) {
            conditions.and(commissionAccumulationMegaF.accumulationDate.loe(accumulationDateLoe));
        }
        if (employeeCode != null) {
            conditions.and(commissionAccumulationMegaF.employeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(commissionAccumulationMegaF)
                .where(conditions)
                .fetch();
    }
}
