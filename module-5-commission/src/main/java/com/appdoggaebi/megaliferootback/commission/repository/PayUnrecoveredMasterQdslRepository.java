package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayUnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QPayUnrecoveredMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayUnrecoveredMaster.payUnrecoveredMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class PayUnrecoveredMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayUnrecoveredMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색
     * @param paymentEq      지급년월 = (exact, null이면 무시)
     * @param paymentLoe     지급년월 <= (누적, null이면 무시)
     * @param employeeCode   사원코드 (null이면 무시)
     * @param latestPerEmployee true이면 사원별 최신행만
     */
    public List<PayUnrecoveredMaster> search(
            String paymentEq,
            String paymentLoe,
            String employeeCode,
            boolean latestPerEmployee) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPaymentEq(paymentEq))
                .and(checkPaymentLoe(paymentLoe))
                .and(checkEmployeeCode(employeeCode));

        if (latestPerEmployee && paymentLoe != null) {
            QPayUnrecoveredMaster sub = new QPayUnrecoveredMaster("sub");
            conditions.and(payUnrecoveredMaster.payment.eq(
                    JPAExpressions.select(sub.payment.max())
                            .from(sub)
                            .where(sub.employeeCode.eq(payUnrecoveredMaster.employeeCode),
                                    sub.payment.loe(paymentLoe))
            ));
        }

        return queryFactory.selectFrom(payUnrecoveredMaster)
                .where(conditions)
                .orderBy(payUnrecoveredMaster.payment.desc())
                .fetch();
    }

    /**
     * 조직 서브쿼리 기반 검색
     */
    public List<PayUnrecoveredMaster> searchWithOrgSubquery(
            String paymentLoe,
            Collection<String> orgStoreCodes, String latestMonth,
            boolean latestPerEmployee) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPaymentLoe(paymentLoe));

        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            conditions.and(payUnrecoveredMaster.employeeCode.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))));
        }

        if (latestPerEmployee && paymentLoe != null) {
            QPayUnrecoveredMaster sub = new QPayUnrecoveredMaster("sub");
            conditions.and(payUnrecoveredMaster.payment.eq(
                    JPAExpressions.select(sub.payment.max())
                            .from(sub)
                            .where(sub.employeeCode.eq(payUnrecoveredMaster.employeeCode),
                                    sub.payment.loe(paymentLoe))));
        }

        return queryFactory.selectFrom(payUnrecoveredMaster)
                .where(conditions)
                .orderBy(payUnrecoveredMaster.payment.desc())
                .fetch();
    }

    private BooleanExpression checkPaymentEq(String payment) {
        return payment != null ? payUnrecoveredMaster.payment.eq(payment) : null;
    }

    private BooleanExpression checkPaymentLoe(String payment) {
        return payment != null ? payUnrecoveredMaster.payment.loe(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payUnrecoveredMaster.employeeCode.eq(employeeCode) : null;
    }
}
