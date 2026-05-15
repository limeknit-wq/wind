package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiCashDAILY;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiCashDAILY.fiCashDAILY;

@Repository
public class FiCashDAILYQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiCashDAILYQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiCashDAILY> search(String startDate, String endDate, String transactionType) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkTransactionType(transactionType));
        return queryFactory.selectFrom(fiCashDAILY)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? fiCashDAILY.dtEntry.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? fiCashDAILY.dtEntry.loe(endDate) : null;
    }

    private BooleanExpression checkTransactionType(String transactionType) {
        if ("입금".equals(transactionType)) {
            return fiCashDAILY.imAmount.gt(0L);
        } else if ("출금".equals(transactionType)) {
            return fiCashDAILY.exAmount.gt(0L);
        }
        return null;
    }
}
