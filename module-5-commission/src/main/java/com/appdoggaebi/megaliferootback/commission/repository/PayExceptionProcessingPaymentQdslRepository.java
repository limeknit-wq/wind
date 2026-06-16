package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingPayment;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayExceptionProcessingPayment.payExceptionProcessingPayment;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class PayExceptionProcessingPaymentQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final ClosingDataCacheService closingDataCacheService;

    public PayExceptionProcessingPaymentQdslRepository(EntityManager em, ClosingDataCacheService closingDataCacheService) {
        this.queryFactory = new JPAQueryFactory(em);
        this.closingDataCacheService = closingDataCacheService;
    }

    public List<PayExceptionProcessingPayment> search(
            String performanceMonth, String performanceMonthTo,
            String employeeCode, String processingEmployee,
            String storeCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkEmployeeCode(employeeCode))
                .and(checkProcessingEmployee(processingEmployee));

        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();
            if (orgStoreCodes != null && !orgStoreCodes.isEmpty() && latestMonth != null) {
                conditions.and(payExceptionProcessingPayment.employeeCode.in(
                        JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                                .from(syClosingEmployeeMaster)
                                .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                        .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))));
            }
        }

        return queryFactory.selectFrom(payExceptionProcessingPayment)
                .where(conditions).fetch();
    }

    private BooleanExpression checkPerformanceMonthRange(String from, String to) {
        if (from != null && to != null && !to.isEmpty() && !to.equals(from)) {
            return payExceptionProcessingPayment.performanceMonth.between(from, to);
        }
        return from != null ? payExceptionProcessingPayment.performanceMonth.eq(from) : null;
    }

    private BooleanExpression checkEmployeeCode(String v) {
        return v != null && !v.isEmpty() ? payExceptionProcessingPayment.employeeCode.eq(v) : null;
    }

    private BooleanExpression checkProcessingEmployee(String v) {
        return v != null && !v.isEmpty() ? payExceptionProcessingPayment.registerEmployeeCode.eq(v) : null;
    }
}
