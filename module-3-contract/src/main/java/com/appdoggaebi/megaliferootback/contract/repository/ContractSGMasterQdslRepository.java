package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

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

    // ── Search Methods ──

    /**
     * 수금마스터 전체 조회 (수금계약조회용) — null 파라미터는 조건에서 제외, orgEmployeeCodes는 자동 청크 분할
     */
    public List<ContractSGMaster> searchAll(
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String policyNumber,
            String contractStatus, String contractorName,
            String insuranceTypeCode,
            String recruitEmployeeCode, String collectionEmployeeCode,
            Set<String> orgEmployeeCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkDateRange(dateFrom, dateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractStatus(contractStatus))
                .and(checkContractorName(contractorName))
                .and(checkInsuranceType(insuranceTypeCode))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode));

        // 조직필터 없음 → 기본 조건만으로 조회
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            List<ContractSGMaster> result = queryFactory
                    .selectFrom(contractSGMaster)
                    .where(base)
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

            BooleanBuilder chunkWhere = new BooleanBuilder(base);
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

    /**
     * 보험사코드+증권번호로 수금마스터 조회 — null 파라미터는 조건에서 제외
     */
    public List<ContractSGMaster> search(
            String insuranceCompanyCode, String policyNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber));
        return queryFactory.selectFrom(contractSGMaster)
                .where(conditions).fetch();
    }

    /**
     * 수금마스터 페이지네이션 조회 (다중 필터)
     */
    public Page<ContractSGMaster> searchPaged(
            String insuranceCompanyCode, String policyNumber,
            String contractorName, String contractStatus,
            String dateFrom, String dateTo,
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractorName(contractorName))
                .and(checkContractStatus(contractStatus))
                .and(checkDateRange(dateFrom, dateTo));

        long total = queryFactory.select(contractSGMaster.count())
                .from(contractSGMaster).where(conditions).fetchOne();

        List<ContractSGMaster> content = queryFactory.selectFrom(contractSGMaster)
                .where(conditions)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    // ── BooleanExpression (private, null -> skip) ──

    /** 수금반영일자(DateValue) BETWEEN — "-" 제거 후 비교 */
    private BooleanExpression checkDateRange(String dateFrom, String dateTo) {
        String normFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
        String normTo = dateTo != null ? dateTo.replace("-", "") : null;
        boolean hasFrom = normFrom != null && !normFrom.isBlank();
        boolean hasTo = normTo != null && !normTo.isBlank();

        if (hasFrom && hasTo) {
            return contractSGMaster.DateValue.between(normFrom, normTo);
        } else if (hasFrom) {
            return contractSGMaster.DateValue.goe(normFrom);
        } else if (hasTo) {
            return contractSGMaster.DateValue.loe(normTo);
        }
        return null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? contractSGMaster.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? contractSGMaster.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkContractStatus(String contractStatus) {
        return (contractStatus != null && !contractStatus.isBlank())
                ? contractSGMaster.contractStatus.eq(contractStatus) : null;
    }

    private BooleanExpression checkContractorName(String contractorName) {
        return (contractorName != null && !contractorName.isBlank())
                ? contractSGMaster.contractorName.contains(contractorName) : null;
    }

    /** 생손보구분: "S"(생보)→ISR1%, "L"(손보)→ISR2% */
    private BooleanExpression checkInsuranceType(String insuranceTypeCode) {
        if (insuranceTypeCode == null || insuranceTypeCode.isBlank()) return null;
        if ("S".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR1%");
        } else if ("L".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR2%");
        }
        return null;
    }

    private BooleanExpression checkRecruitEmployeeCode(String recruitEmployeeCode) {
        return (recruitEmployeeCode != null && !recruitEmployeeCode.isBlank())
                ? contractSGMaster.colUnnamed3.eq(recruitEmployeeCode) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String collectionEmployeeCode) {
        return (collectionEmployeeCode != null && !collectionEmployeeCode.isBlank())
                ? contractSGMaster.colUnnamed4.eq(collectionEmployeeCode) : null;
    }
}
