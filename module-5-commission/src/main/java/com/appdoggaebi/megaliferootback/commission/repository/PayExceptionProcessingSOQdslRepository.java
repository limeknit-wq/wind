package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingSO;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayExceptionProcessingSO.payExceptionProcessingSO;

@Repository
public class PayExceptionProcessingSOQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayExceptionProcessingSOQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<PayExceptionProcessingSO> search(String performanceMonth,
                                                  String performanceMonthTo,
                                                  String collectionEmployee,
                                                  String insuranceCompanyCode,
                                                  String paymentDeductionItem,
                                                  String exceptionType,
                                                  Set<String> employeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkCollectionEmployee(collectionEmployee))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPaymentDeductionItem(paymentDeductionItem))
                .and(checkExceptionType(exceptionType))
                .and(checkEmployeeCodes(employeeCodes));
        return queryFactory.selectFrom(payExceptionProcessingSO)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonthRange(String from, String to) {
        if (from != null && to != null && !to.isEmpty() && !to.equals(from)) {
            return payExceptionProcessingSO.performanceMonth.between(from, to);
        }
        return from != null ? payExceptionProcessingSO.performanceMonth.eq(from) : null;
    }

    private BooleanExpression checkCollectionEmployee(String collectionEmployee) {
        return collectionEmployee != null && !collectionEmployee.isEmpty()
                ? payExceptionProcessingSO.collectionEmployee.eq(collectionEmployee) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()
                ? payExceptionProcessingSO.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkPaymentDeductionItem(String paymentDeductionItem) {
        return paymentDeductionItem != null && !paymentDeductionItem.isEmpty()
                ? payExceptionProcessingSO.paymentDeductionItem.contains(paymentDeductionItem) : null;
    }

    private BooleanExpression checkExceptionType(String exceptionType) {
        return exceptionType != null && !exceptionType.isEmpty()
                ? payExceptionProcessingSO.exceptionType.eq(exceptionType) : null;
    }

    private BooleanExpression checkEmployeeCodes(Set<String> employeeCodes) {
        return employeeCodes != null && !employeeCodes.isEmpty()
                ? payExceptionProcessingSO.collectionEmployee.in(employeeCodes) : null;
    }
}
