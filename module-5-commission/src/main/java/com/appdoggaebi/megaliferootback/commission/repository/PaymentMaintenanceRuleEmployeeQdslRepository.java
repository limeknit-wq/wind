package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaymentMaintenanceRuleEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPaymentMaintenanceRuleEmployee.paymentMaintenanceRuleEmployee;

/**
 * 지급_유지규정_사원 QueryDSL Repository
 * — 수수료규정등록(MCB) 화면 2개 탭
 *   1) 지급규정등록 탭: SP pay:PayRuleReg_Busan_s 재현 (사원별 규정 + 점포/사원 enrichment)
 *   2) 규정조회 탭: SP pay:PayRuleReg_Busan_Ins 재현 (규정 목록, 수수료직급 필터)
 *
 * NOTE: DB의 본부코드 필드는 대부분 빈값. SP는 사업단코드(storeCode)로 조직 BFS를 통해
 * 사원코드를 확보한 후 JOIN하는 방식. 여기서는 사원코드 Set 기반 필터를 사용한다.
 */
@Slf4j
@Repository
public class PaymentMaintenanceRuleEmployeeQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PaymentMaintenanceRuleEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 지급규정등록 탭 — 사원별 유지규정 조회
     * @param employeeCodes null이면 조직 필터 없음(전체), 비어있으면 0건 반환
     */
    public List<PaymentMaintenanceRuleEmployee> searchRegister(
            Collection<String> employeeCodes,
            String insuranceCompanyType, String productInsuranceType, boolean includeEnded) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder builder = new BooleanBuilder()
                .and(eqInsuranceCompanyType(insuranceCompanyType))
                .and(eqProductInsuranceType(productInsuranceType));

        // 사원코드 필터 (조직 필터 적용된 경우)
        if (employeeCodes != null) {
            if (employeeCodes.isEmpty()) {
                return List.of();
            }
            builder.and(paymentMaintenanceRuleEmployee.employeeCode.in(employeeCodes));
        }

        // 현재규정: 종료구분이 'Y'가 아닌 건만 (null, space 포함)
        if (!includeEnded) {
            builder.and(paymentMaintenanceRuleEmployee.endType.isNull()
                    .or(paymentMaintenanceRuleEmployee.endType.ne("Y")));
        }

        List<PaymentMaintenanceRuleEmployee> result = queryFactory
                .selectFrom(paymentMaintenanceRuleEmployee)
                .where(builder)
                .orderBy(paymentMaintenanceRuleEmployee.seq.asc())
                .fetch();

        log.info("[PERF] PaymentMaintenanceRuleEmployee searchRegister: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    /**
     * 규정조회 탭 — 보험사구분 + 수수료직급 기반 규정 조회
     * @param employeeCodes null이면 조직 필터 없음(전체), 비어있으면 0건 반환
     */
    public List<PaymentMaintenanceRuleEmployee> searchView(
            Collection<String> employeeCodes,
            String insuranceCompanyType, String commissionPosition) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder builder = new BooleanBuilder()
                .and(eqInsuranceCompanyType(insuranceCompanyType))
                .and(eqCommissionPosition(commissionPosition));

        if (employeeCodes != null) {
            if (employeeCodes.isEmpty()) {
                return List.of();
            }
            builder.and(paymentMaintenanceRuleEmployee.employeeCode.in(employeeCodes));
        }

        List<PaymentMaintenanceRuleEmployee> result = queryFactory
                .selectFrom(paymentMaintenanceRuleEmployee)
                .where(builder)
                .orderBy(paymentMaintenanceRuleEmployee.startDate.asc(),
                         paymentMaintenanceRuleEmployee.endDate.asc())
                .fetch();

        log.info("[PERF] PaymentMaintenanceRuleEmployee searchView: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── 필터 헬퍼 ──

    private BooleanExpression eqInsuranceCompanyType(String type) {
        return hasText(type) ? paymentMaintenanceRuleEmployee.insuranceCompanyType.eq(type) : null;
    }

    private BooleanExpression eqProductInsuranceType(String type) {
        return hasText(type) ? paymentMaintenanceRuleEmployee.productInsuranceType.eq(type) : null;
    }

    private BooleanExpression eqCommissionPosition(String position) {
        return hasText(position) ? paymentMaintenanceRuleEmployee.commissionPositionGrade.eq(position) : null;
    }

    private static boolean hasText(String s) {
        return s != null && !s.isBlank();
    }
}
