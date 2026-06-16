package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionException2.payCommissionException2;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class PayCommissionException2QdslRepository {

    private final JPAQueryFactory queryFactory;
    private final ClosingDataCacheService closingDataCacheService;

    public PayCommissionException2QdslRepository(EntityManager em, ClosingDataCacheService closingDataCacheService) {
        this.queryFactory = new JPAQueryFactory(em);
        this.closingDataCacheService = closingDataCacheService;
    }

    /**
     * 통합 검색 — 예외처리(기타지급,공제) 조회 (기존 PaySettlementOChService용)
     */
    public List<PayCommissionException2> search(
            String performanceMonth,
            String storeCode,
            String employeeCode,
            String exceptionType,
            String insuranceCompanyCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkExceptionType(exceptionType))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode));

        applyOrgFilter(conditions, storeCode);

        return queryFactory.selectFrom(payCommissionException2)
                .where(conditions)
                .orderBy(payCommissionException2.performanceMonth.desc(),
                        payCommissionException2.serialNumber.asc())
                .fetch();
    }

    /**
     * 예외처리(수입_지급) 탭 — Pay_수수료_예외처리2 조회
     */
    public List<PayCommissionException2> searchForExceptionTab(
            String performanceMonth, String performanceMonthTo,
            String collectionEmployee, String processingEmployee,
            String insuranceCompanyCode, String paymentDeductionItem,
            String exceptionType, String storeCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkEmployeeCode(collectionEmployee))
                .and(checkProcessingEmployee(processingEmployee))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPaymentDeductionItem(paymentDeductionItem))
                .and(checkExceptionType(exceptionType));

        applyOrgFilter(conditions, storeCode);

        return queryFactory.selectFrom(payCommissionException2)
                .where(conditions)
                .orderBy(payCommissionException2.performanceMonth.desc(),
                        payCommissionException2.serialNumber.asc())
                .fetch();
    }

    private void applyOrgFilter(BooleanBuilder conditions, String storeCode) {
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (storeCode == null || storeCode.isEmpty()) return;
        Set<String> orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
        String latestMonth = closingDataCacheService.getLatestMonth();
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty() && latestMonth != null) {
            conditions.and(payCommissionException2.collectionEmployee.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))));
        }
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.performanceMonth.eq(v) : null;
    }

    private BooleanExpression checkPerformanceMonthRange(String from, String to) {
        if (from != null && to != null && !to.isEmpty() && !to.equals(from)) {
            return payCommissionException2.performanceMonth.between(from, to);
        }
        return from != null ? payCommissionException2.performanceMonth.eq(from) : null;
    }

    private BooleanExpression checkEmployeeCode(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.collectionEmployee.eq(v) : null;
    }

    private BooleanExpression checkProcessingEmployee(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.registerEmployeeCode.eq(v) : null;
    }

    private BooleanExpression checkExceptionType(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.exceptionType.eq(v) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.insuranceCompanyCode.eq(v) : null;
    }

    private BooleanExpression checkPaymentDeductionItem(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.paymentDeductionItem.contains(v) : null;
    }
}
