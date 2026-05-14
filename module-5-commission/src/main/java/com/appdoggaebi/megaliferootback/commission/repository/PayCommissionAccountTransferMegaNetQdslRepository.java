package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionAccountTransferMegaNet;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionAccountTransferMegaNet.payCommissionAccountTransferMegaNet;

@Repository
public class PayCommissionAccountTransferMegaNetQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayCommissionAccountTransferMegaNetQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<PayCommissionAccountTransferMegaNet> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(payCommissionAccountTransferMegaNet)
                .where(payCommissionAccountTransferMegaNet.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<PayCommissionAccountTransferMegaNet> findByPerformanceMonthAndEmployeeCodeIn(
            String performanceMonth, Collection<String> employeeCodes) {
        return queryFactory.selectFrom(payCommissionAccountTransferMegaNet)
                .where(payCommissionAccountTransferMegaNet.performanceMonth.eq(performanceMonth),
                       payCommissionAccountTransferMegaNet.employeeCode.in(employeeCodes))
                .fetch();
    }
}
