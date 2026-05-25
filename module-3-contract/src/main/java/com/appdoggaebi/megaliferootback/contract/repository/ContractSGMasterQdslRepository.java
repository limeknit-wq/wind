package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractSGMaster.contractSGMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 수금마스터(계약_수금마스터) QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
 */
@Slf4j
@Repository
public class ContractSGMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractSGMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ── Search Methods ──

    /**
     * 수금마스터 전체 조회 (수금계약조회용) — null 파라미터는 조건에서 제외
     * 조직필터: orgStoreCodes(BFS 하위 점포코드) + latestMonth → DB 서브쿼리 1회
     */
    public List<ContractSGMaster> search(
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String policyNumber,
            String contractStatus, String contractorName,
            String insuranceTypeCode,
            String recruitEmployeeCode, String collectionEmployeeCode,
            Collection<String> orgStoreCodes, String latestMonth,
            String lastPaymentMonth, String managementMode) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkDateRange(dateFrom, dateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractStatus(contractStatus))
                .and(checkContractorName(contractorName))
                .and(checkInsuranceType(insuranceTypeCode))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkLastPaymentMonth(lastPaymentMonth));

        // 조직 필터: SP P_CollectionList_수금리스트 기준
        // @관리구분='O'(모집사원) → 모집인사번(colUnnamed3) 기준
        // 그 외(수금사원, 기본값) → 수금인사번(colUnnamed4) 기준
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            var empCodePath = "O".equals(managementMode)
                    ? contractSGMaster.colUnnamed3   // 모집인사번
                    : contractSGMaster.colUnnamed4;  // 수금인사번 (기본)
            base.and(empCodePath.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))
            ));
        }

        List<ContractSGMaster> result = queryFactory
                .selectFrom(contractSGMaster)
                .where(base)
                .fetch();
        log.info("[PERF-SG-QDsl] search(서브쿼리): {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size());
        return result;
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

    /** 최종월도(colUnnamed) 필터 — YYYYMM 형식으로 startsWith 비교 */
    private BooleanExpression checkLastPaymentMonth(String lastPaymentMonth) {
        if (lastPaymentMonth == null || lastPaymentMonth.isBlank()) return null;
        String norm = lastPaymentMonth.replace("-", "");
        if (norm.length() >= 6) {
            return contractSGMaster.colUnnamed.startsWith(norm.substring(0, 6));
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
