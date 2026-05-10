package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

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

    public InsuranceProductComparisonQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 확인서출력 조회
     * - 기본 필터: 신청일자 범위, 보험사코드, 계약자명, 보험상품명, 사원코드
     * - 조직필터: orgEmployeeCodes 사원코드셋 → 2000건씩 청크 분할
     */
    public List<InsuranceProductBGSNameHOSMR> searchAll(
            String startDate, String endDate,
            String insuranceCompanyCode, String contractorName,
            String productName, String employeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder baseWhere = buildBaseCondition(
                startDate, endDate, insuranceCompanyCode,
                contractorName, productName, employeeCode);

        // 사원코드 단건 지정 또는 조직필터 없음
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            List<InsuranceProductBGSNameHOSMR> result = queryFactory
                    .selectFrom(insuranceProductBGSNameHOSMR)
                    .where(baseWhere)
                    .fetch();
            log.info("[PERF-CONFIRM-QDsl] 조회: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // IN절 청크 분할 (MSSQL 2100 제한) — 2000건씩
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, InsuranceProductBGSNameHOSMR> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            long ct0 = System.currentTimeMillis();
            queryFactory.selectFrom(insuranceProductBGSNameHOSMR)
                    .where(baseWhere.and(insuranceProductBGSNameHOSMR.EmployeeCode.in(chunk)))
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

    private BooleanBuilder buildBaseCondition(
            String startDate, String endDate,
            String insuranceCompanyCode, String contractorName,
            String productName, String employeeCode) {

        BooleanBuilder builder = new BooleanBuilder();

        // 보험상품 NOT NULL (미완성 데이터 제외)
        builder.and(insuranceProductBGSNameHOSMR.insuranceProduct.isNotNull());

        // 신청일자 범위
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
            builder.and(insuranceProductBGSNameHOSMR.requestDate.between(normFrom, normTo));
        } else if (StringUtils.hasText(normFrom)) {
            builder.and(insuranceProductBGSNameHOSMR.requestDate.goe(normFrom));
        } else if (StringUtils.hasText(normTo)) {
            builder.and(insuranceProductBGSNameHOSMR.requestDate.loe(normTo));
        }

        // 보험사코드
        if (StringUtils.hasText(insuranceCompanyCode)) {
            builder.and(insuranceProductBGSNameHOSMR.insuranceCompanyCode.eq(insuranceCompanyCode));
        }

        // 계약자명 (LIKE)
        if (StringUtils.hasText(contractorName)) {
            builder.and(insuranceProductBGSNameHOSMR.contractor.contains(contractorName));
        }

        // 보험상품명 (LIKE)
        if (StringUtils.hasText(productName)) {
            builder.and(insuranceProductBGSNameHOSMR.insuranceProduct.contains(productName));
        }

        // 사원코드 단건
        if (StringUtils.hasText(employeeCode)) {
            builder.and(insuranceProductBGSNameHOSMR.EmployeeCode.eq(employeeCode));
        }

        return builder;
    }
}
