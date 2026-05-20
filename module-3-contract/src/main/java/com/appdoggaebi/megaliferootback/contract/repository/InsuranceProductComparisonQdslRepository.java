package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.common.domain.entity.QInsuranceProductBGSNameHOSMR.insuranceProductBGSNameHOSMR;

/**
 * 보험상품비교설명확인서(확인서출력) QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 2000건씩 청크 분할
 */
@Slf4j
@Repository
public class InsuranceProductComparisonQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public InsuranceProductComparisonQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 확인서출력 조회 — null 파라미터는 조건에서 제외, orgEmployeeCodes는 자동 청크 분할
     */
    public List<InsuranceProductBGSNameHOSMR> searchAll(
            String startDate, String endDate,
            String insuranceCompanyCode, String contractorName,
            String productName, String employeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(insuranceProductBGSNameHOSMR.insuranceProduct.isNotNull())
                .and(checkDateRange(startDate, endDate))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkContractorName(contractorName))
                .and(checkProductName(productName))
                .and(checkEmployeeCode(employeeCode));

        // 사원코드 단건 지정 또는 조직필터 없음
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            List<InsuranceProductBGSNameHOSMR> result = queryFactory
                    .selectFrom(insuranceProductBGSNameHOSMR)
                    .where(base)
                    .fetch();
            log.info("[PERF-CONFIRM-QDsl] 조회: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // IN절 청크 분할 (MSSQL 2100 제한)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, InsuranceProductBGSNameHOSMR> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        em.clear();
        org.hibernate.Session session = em.unwrap(org.hibernate.Session.class);
        session.setDefaultReadOnly(true);

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            long ct0 = System.currentTimeMillis();
            queryFactory.selectFrom(insuranceProductBGSNameHOSMR)
                    .where(base, insuranceProductBGSNameHOSMR.EmployeeCode.in(chunk))
                    .fetch()
                    .forEach(r -> {
                        String key = r.getApplication() + "|" + r.getApplicationSerialNumber();
                        merged.putIfAbsent(key, r);
                    });
            chunkCount++;
            log.info("[PERF-CONFIRM-QDsl] chunk#{} {}건: {}ms",
                    chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-CONFIRM-QDsl] 전체: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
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
