package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import static com.appdoggaebi.megaliferootback.common.domain.entity.QInsuranceProductBGSNameHOSMR.insuranceProductBGSNameHOSMR;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 보험상품비교설명확인서(확인서출력) QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
 */
@Slf4j
@Repository
public class InsuranceProductComparisonQdslRepository {

    private final JPAQueryFactory queryFactory;

    public InsuranceProductComparisonQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 확인서출력 조회 — null 파라미터는 조건에서 제외
     * 조직필터: orgStoreCodes(BFS 하위 점포코드) + latestMonth → DB 서브쿼리 1회
     */
    public List<InsuranceProductBGSNameHOSMR> searchAll(
            String startDate, String endDate,
            String insuranceCompanyCode, String contractorName,
            String productName, String employeeCode,
            Collection<String> orgStoreCodes, String latestMonth) {

        long t0 = System.currentTimeMillis();

        // SP P_보험상품비교설명확인서_조회 기준:
        // - 보험상품 IS NOT NULL (기존)
        // - 계약자 IS NOT NULL (SP: NULL LIKE '%' = FALSE → 제외)
        BooleanBuilder base = new BooleanBuilder()
                .and(insuranceProductBGSNameHOSMR.insuranceProduct.isNotNull())
                .and(insuranceProductBGSNameHOSMR.contractor.isNotNull())
                .and(checkDateRange(startDate, endDate))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkContractorName(contractorName))
                .and(checkProductName(productName))
                .and(checkEmployeeCode(employeeCode));

        // 조직 필터: 서브쿼리 방식
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            base.and(insuranceProductBGSNameHOSMR.EmployeeCode.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))
            ));
        }

        List<InsuranceProductBGSNameHOSMR> result = queryFactory
                .selectFrom(insuranceProductBGSNameHOSMR)
                .where(base)
                .orderBy(insuranceProductBGSNameHOSMR.modifyDate.desc())
                .fetch();
        log.info("[PERF-CONFIRM-QDsl] search(서브쿼리): {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size());
        return result;
    }

    // ── BooleanExpression (private, null -> skip) ──

    /** 신청일자 범위 */
    private BooleanExpression checkDateRange(String startDate, String endDate) {
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        boolean hasFrom = normFrom != null && !normFrom.isBlank();
        boolean hasTo = normTo != null && !normTo.isBlank();

        if (hasFrom && hasTo) {
            return insuranceProductBGSNameHOSMR.requestDate.between(normFrom, normTo);
        } else if (hasFrom) {
            return insuranceProductBGSNameHOSMR.requestDate.goe(normFrom);
        } else if (hasTo) {
            return insuranceProductBGSNameHOSMR.requestDate.loe(normTo);
        }
        return null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? insuranceProductBGSNameHOSMR.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkContractorName(String contractorName) {
        return (contractorName != null && !contractorName.isBlank())
                ? insuranceProductBGSNameHOSMR.contractor.contains(contractorName) : null;
    }

    private BooleanExpression checkProductName(String productName) {
        return (productName != null && !productName.isBlank())
                ? insuranceProductBGSNameHOSMR.insuranceProduct.contains(productName) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isBlank())
                ? insuranceProductBGSNameHOSMR.EmployeeCode.eq(employeeCode) : null;
    }
}
