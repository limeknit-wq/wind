package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayUnrecoveredDetail;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayUnrecoveredDetail.payUnrecoveredDetail;

@Repository
public class PayUnrecoveredDetailQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayUnrecoveredDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 지급년월 + 사원코드로 조회, 작업구분 <> '자동' 필터
     */
    public List<PayUnrecoveredDetail> searchNonAuto(String payment, String employeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment))
                .and(checkEmployeeCode(employeeCode))
                .and(payUnrecoveredDetail.workType.ne("자동"));
        return queryFactory.selectFrom(payUnrecoveredDetail)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payUnrecoveredDetail.payment.eq(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payUnrecoveredDetail.employeeCode.eq(employeeCode) : null;
    }
}
