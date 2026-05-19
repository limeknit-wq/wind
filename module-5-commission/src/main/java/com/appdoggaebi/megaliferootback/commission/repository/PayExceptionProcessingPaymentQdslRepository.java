package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingPayment;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayExceptionProcessingPayment.payExceptionProcessingPayment;

@Repository
public class PayExceptionProcessingPaymentQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayExceptionProcessingPaymentQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<PayExceptionProcessingPayment> search(String performanceMonth,
                                                       String performanceMonthTo,
                                                       String employeeCode,
                                                       String processingEmployee,
                                                       Set<String> employeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkEmployeeCode(employeeCode))
                .and(checkProcessingEmployee(processingEmployee))
                .and(checkEmployeeCodes(employeeCodes));
        return queryFactory.selectFrom(payExceptionProcessingPayment)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonthRange(String from, String to) {
        if (from != null && to != null && !to.isEmpty() && !to.equals(from)) {
            return payExceptionProcessingPayment.performanceMonth.between(from, to);
        }
        return from != null ? payExceptionProcessingPayment.performanceMonth.eq(from) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null && !employeeCode.isEmpty()
                ? payExceptionProcessingPayment.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkProcessingEmployee(String processingEmployee) {
        return processingEmployee != null && !processingEmployee.isEmpty()
                ? payExceptionProcessingPayment.registerEmployeeCode.eq(processingEmployee) : null;
    }

    private BooleanExpression checkEmployeeCodes(Set<String> employeeCodes) {
        return employeeCodes != null && !employeeCodes.isEmpty()
                ? payExceptionProcessingPayment.employeeCode.in(employeeCodes) : null;
    }
}
