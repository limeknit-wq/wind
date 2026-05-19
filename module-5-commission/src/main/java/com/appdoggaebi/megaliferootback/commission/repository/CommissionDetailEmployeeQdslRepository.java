package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;

@Repository
public class CommissionDetailEmployeeQdslRepository {

    private static final int CHUNK_SIZE = 2000;
    private static final int QUERY_TIMEOUT_SECONDS = 30;

    private final JPAQueryFactory queryFactory;

    public CommissionDetailEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 동적 필터 조합 조회 — 모든 조건을 DB 레벨에서 처리
     */
    public List<CommissionDetailEmployee> search(
            String performanceMonth,
            String performanceMonthTo,
            String storeCode,
            String employeeCode,
            String partnerCompany,
            String insuranceTypeCode,
            String policyNumber,
            String commissionType,
            String contractType) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkStoreCode(storeCode))
                .and(checkEmployeeCode(employeeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkCommissionType(commissionType))
                .and(checkContractType(contractType));

        // partnerCompany vs insuranceTypeCode (partnerCompany 우선)
        if (partnerCompany != null && !partnerCompany.isEmpty()) {
            builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
            } else if ("nonlife".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR2"));
            }
        }

        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(builder)
                .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                .fetch();
    }

    /**
     * 업적년월 범위 + 사원코드 조회
     */
    public List<CommissionDetailEmployee> searchByRange(
            String employeeCode,
            String startMonth,
            String endMonth) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkPerformanceMonthBetween(startMonth, endMonth));
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(builder).fetch();
    }

    /**
     * 업적년월 + 사원코드 IN절 + 추가 필터 (CHUNK 대응)
     */
    public List<CommissionDetailEmployee> searchByEmployeeCodes(
            String performanceMonth,
            String performanceMonthTo,
            Collection<String> employeeCodes,
            String partnerCompany,
            String insuranceTypeCode,
            String policyNumber,
            String commissionType,
            String contractType) {

        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder builder = new BooleanBuilder()
                    .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                    .and(commissionDetailEmployee.employeeCode.in(chunk))
                    .and(checkPolicyNumber(policyNumber))
                    .and(checkCommissionType(commissionType))
                    .and(checkContractType(contractType));
            // partnerCompany vs insuranceTypeCode (partnerCompany 우선)
            if (partnerCompany != null && !partnerCompany.isEmpty()) {
                builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
            } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
                if ("life".equals(insuranceTypeCode)) {
                    builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
                } else if ("nonlife".equals(insuranceTypeCode)) {
                    builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR2"));
                }
            }
            result.addAll(queryFactory.selectFrom(commissionDetailEmployee)
                    .where(builder)
                    .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                    .fetch());
        }
        return result;
    }

    /**
     * 업적년월 + 본부코드 IN절 + 추가 필터 (대규모 조직용 — 하위점포코드 Set 기반)
     */
    public List<CommissionDetailEmployee> searchByHqCodes(
            String performanceMonth,
            String performanceMonthTo,
            Collection<String> headquartersCodes,
            String partnerCompany,
            String insuranceTypeCode,
            String policyNumber,
            String commissionType,
            String contractType) {

        if (headquartersCodes == null || headquartersCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(headquartersCodes);
        List<CommissionDetailEmployee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder builder = new BooleanBuilder()
                    .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                    .and(commissionDetailEmployee.headquartersCode.in(chunk))
                    .and(checkPolicyNumber(policyNumber))
                    .and(checkCommissionType(commissionType))
                    .and(checkContractType(contractType));
            if (partnerCompany != null && !partnerCompany.isEmpty()) {
                builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
            } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
                if ("life".equals(insuranceTypeCode)) {
                    builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
                } else if ("nonlife".equals(insuranceTypeCode)) {
                    builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR2"));
                }
            }
            result.addAll(queryFactory.selectFrom(commissionDetailEmployee)
                    .where(builder)
                    .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                    .fetch());
        }
        return result;
    }

    /**
     * 업적년월의 distinct 증권번호 목록
     */
    public List<String> findDistinctPolicyNumbersByPerformanceMonth(String month) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(month));
        return queryFactory.select(commissionDetailEmployee.policyNumber).distinct()
                .from(commissionDetailEmployee)
                .where(conditions)
                .fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? commissionDetailEmployee.performanceMonth.eq(performanceMonth) : null;
    }

    /**
     * 업적년월 범위 조회: performanceMonthTo가 있으면 between, 없으면 eq
     */
    private BooleanExpression checkPerformanceMonthRange(String performanceMonth, String performanceMonthTo) {
        if (performanceMonth == null) return null;
        if (performanceMonthTo != null && !performanceMonthTo.isEmpty()) {
            return commissionDetailEmployee.performanceMonth.between(performanceMonth, performanceMonthTo);
        }
        return commissionDetailEmployee.performanceMonth.eq(performanceMonth);
    }

    /**
     * 계약구분 필터 (상품종류 컬럼 매핑: 장기/일반 등)
     */
    private BooleanExpression checkContractType(String contractType) {
        return (contractType != null && !contractType.isEmpty()) ? commissionDetailEmployee.productCategory.eq(contractType) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? commissionDetailEmployee.headquartersCode.eq(storeCode) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionDetailEmployee.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkPartnerCompany(String partnerCompany) {
        return (partnerCompany != null && !partnerCompany.isEmpty()) ? commissionDetailEmployee.partnerCompany.eq(partnerCompany) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isEmpty()) ? commissionDetailEmployee.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkCommissionType(String commissionType) {
        return (commissionType != null && !commissionType.isEmpty()) ? commissionDetailEmployee.commissionType.eq(commissionType) : null;
    }

    private BooleanExpression checkPerformanceMonthBetween(String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionDetailEmployee.performanceMonth.between(startMonth, endMonth);
        }
        return null;
    }
}
