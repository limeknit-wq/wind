package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractSGMaster.contractSGMaster;

/**
 * 수금마스터(계약_수금마스터) QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 2000건씩 청크 분할
 */
@Slf4j
@Repository
public class ContractSGMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;

    public ContractSGMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 수금마스터 전체 조회 (수금계약조회용)
     * - 기본 필터: 수금반영일자 범위, 보험사코드, 증권번호, 계약상태, 계약자명, 생손보, 모집/수금사원
     * - 조직필터: orgEmployeeCodes(수금인사번 IN) → 2000건씩 청크 분할
     */
    public List<ContractSGMaster> searchAll(
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String policyNumber,
            String contractStatus, String contractorName,
            String insuranceTypeCode,
            String recruitEmployeeCode, String collectionEmployeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder baseWhere = buildBaseCondition(
                dateFrom, dateTo, insuranceCompanyCode, policyNumber,
                contractStatus, contractorName, insuranceTypeCode,
                recruitEmployeeCode, collectionEmployeeCode);

        // 조직필터 없음 → 기본 조건만으로 조회
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            List<ContractSGMaster> result = queryFactory
                    .selectFrom(contractSGMaster)
                    .where(baseWhere)
                    .fetch();
            log.info("[PERF-SG-QDsl] 전체조회(org없음): {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // IN절 청크 분할 (MSSQL 2100 제한) — 수금인사번(colUnnamed4) 기준
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, ContractSGMaster> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            long ct0 = System.currentTimeMillis();

            BooleanBuilder chunkWhere = new BooleanBuilder(baseWhere);
            chunkWhere.and(contractSGMaster.colUnnamed4.in(chunk));

            queryFactory.selectFrom(contractSGMaster)
                    .where(chunkWhere)
                    .fetch()
                    .forEach(sg -> {
                        // composite key로 중복 제거
                        String key = sg.getInsuranceCompanyCode() + "|"
                                + sg.getPolicyNumber() + "|"
                                + sg.getPaymentInstallment() + "|"
                                + sg.getDateValue();
                        merged.putIfAbsent(key, sg);
                    });
            chunkCount++;
            log.info("[PERF-SG-QDsl] chunk#{} {}건: {}ms",
                    chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-SG-QDsl] 전체: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    // ========== Base Condition Builder ==========

    private BooleanBuilder buildBaseCondition(
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String policyNumber,
            String contractStatus, String contractorName,
            String insuranceTypeCode,
            String recruitEmployeeCode, String collectionEmployeeCode) {

        BooleanBuilder bb = new BooleanBuilder();

        bb.and(dateValueBetween(dateFrom, dateTo));
        bb.and(eqIfPresent(contractSGMaster.insuranceCompanyCode, insuranceCompanyCode));
        bb.and(eqIfPresent(contractSGMaster.policyNumber, policyNumber));
        bb.and(eqIfPresent(contractSGMaster.contractStatus, contractStatus));
        bb.and(likeIfPresent(contractSGMaster.contractorName, contractorName));
        bb.and(insuranceTypeLike(insuranceTypeCode));
        bb.and(eqIfPresent(contractSGMaster.colUnnamed3, recruitEmployeeCode));
        bb.and(eqIfPresent(contractSGMaster.colUnnamed4, collectionEmployeeCode));

        return bb;
    }

    // ========== Static Helper Methods ==========

    /** 값이 있으면 eq 조건, 없으면 null */
    private static BooleanExpression eqIfPresent(StringPath path, String value) {
        return StringUtils.hasText(value) ? path.eq(value) : null;
    }

    /** 값이 있으면 LIKE '%value%' 조건, 없으면 null */
    private static BooleanExpression likeIfPresent(StringPath path, String value) {
        return StringUtils.hasText(value) ? path.contains(value) : null;
    }

    /**
     * 수금반영일자(DateValue) BETWEEN 조건
     * "-" 제거 후 비교 (YYYYMMDD 형식)
     */
    private static BooleanExpression dateValueBetween(String dateFrom, String dateTo) {
        String normFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
        String normTo = dateTo != null ? dateTo.replace("-", "") : null;

        if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
            return contractSGMaster.DateValue.between(normFrom, normTo);
        } else if (StringUtils.hasText(normFrom)) {
            return contractSGMaster.DateValue.goe(normFrom);
        } else if (StringUtils.hasText(normTo)) {
            return contractSGMaster.DateValue.loe(normTo);
        }
        return null;
    }

    /**
     * 생손보구분 필터
     * "S"(생보) → insuranceCompanyCode LIKE 'ISR1%'
     * "L"(손보) → insuranceCompanyCode LIKE 'ISR2%'
     */
    private static BooleanExpression insuranceTypeLike(String insuranceTypeCode) {
        if (!StringUtils.hasText(insuranceTypeCode)) return null;
        if ("S".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR1%");
        } else if ("L".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR2%");
        }
        return null;
    }

    // ======================== 단건/목록 조회 + 페이지네이션 ========================

    /** 보험사코드+증권번호로 수금마스터 조회 */
    public List<ContractSGMaster> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber) {
        return queryFactory.selectFrom(contractSGMaster)
                .where(contractSGMaster.insuranceCompanyCode.eq(insuranceCompanyCode),
                       contractSGMaster.policyNumber.eq(policyNumber))
                .fetch();
    }

    /**
     * 수금마스터 페이지네이션 조회 (다중 필터)
     */
    public Page<ContractSGMaster> searchPaged(
            String insuranceCompanyCode, String policyNumber,
            String contractorName, String contractStatus,
            String dateFrom, String dateTo,
            Pageable pageable) {

        BooleanBuilder where = new BooleanBuilder();
        where.and(eqIfPresent(contractSGMaster.insuranceCompanyCode, insuranceCompanyCode));
        where.and(eqIfPresent(contractSGMaster.policyNumber, policyNumber));
        where.and(likeIfPresent(contractSGMaster.contractorName, contractorName));
        where.and(eqIfPresent(contractSGMaster.contractStatus, contractStatus));
        where.and(dateValueBetween(dateFrom, dateTo));

        long total = queryFactory.select(contractSGMaster.count())
                .from(contractSGMaster).where(where).fetchOne();

        List<ContractSGMaster> content = queryFactory.selectFrom(contractSGMaster)
                .where(where)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    /**
     * 최종월도(colUnnamed) LIKE 필터
     * 202201 → LIKE '202201%' ("-" 제거 후)
     */
    private static BooleanExpression lastPaymentMonthEq(String lastPaymentMonth) {
        if (!StringUtils.hasText(lastPaymentMonth)) return null;
        String norm = lastPaymentMonth.replace("-", "");
        return contractSGMaster.colUnnamed.like(norm + "%");
    }
}
