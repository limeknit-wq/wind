package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionException2.payCommissionException2;

@Repository
public class PayCommissionException2QdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayCommissionException2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 예외처리(기타지급,공제) 조회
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

        // storeCode → 본부코드/지사코드/지점코드/센터코드/팀코드 중 매칭
        if (storeCode != null && !storeCode.isBlank()) {
            conditions.and(
                    payCommissionException2.headquartersCode.eq(storeCode)
                            .or(payCommissionException2.branchCode.eq(storeCode))
                            .or(payCommissionException2.subBranchCode.eq(storeCode))
                            .or(payCommissionException2.centerCode.eq(storeCode))
                            .or(payCommissionException2.teamCode.eq(storeCode))
            );
        }

        return queryFactory.selectFrom(payCommissionException2)
                .where(conditions)
                .orderBy(payCommissionException2.performanceMonth.desc(),
                        payCommissionException2.serialNumber.asc())
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.performanceMonth.eq(v) : null;
    }

    private BooleanExpression checkEmployeeCode(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.collectionEmployee.eq(v) : null;
    }

    private BooleanExpression checkExceptionType(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.exceptionType.eq(v) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String v) {
        return v != null && !v.isEmpty() ? payCommissionException2.insuranceCompanyCode.eq(v) : null;
    }
}
