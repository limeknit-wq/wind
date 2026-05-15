package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeJInfoJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeJInfoJ.employeeJInfoJ;

@Slf4j
@Repository
public class EmployeeJInfoJQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeJInfoJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 서울보증보험관리 조회 (탭별 필터 분기)
     * tab 0: 심사신청 — requestDate 범위
     * tab 1: 가입현황 — insuranceContractStatus NOT NULL/blank, colUnnamed IN (A, K)
     * tab 2: 보증청구 — guaranteeInsurance_Yn = 'Y'
     */
    public List<EmployeeJInfoJ> searchGuarantees(
            int tab,
            String startDate, String endDate,
            String status, String contractStatus,
            String enrollmentMethod, String category,
            String employeeCode, Set<String> orgEmployeeCodes) {

        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > CHUNK_SIZE) {
            List<EmployeeJInfoJ> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(orgEmployeeCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder builder = buildGuaranteeConditions(tab, startDate, endDate, status, contractStatus, enrollmentMethod, category, employeeCode);
                builder.and(employeeJInfoJ.employeeCode.in(chunk));
                allResults.addAll(
                        queryFactory.selectFrom(employeeJInfoJ)
                                .where(builder)
                                .fetch()
                );
            }
            // dedup by composite PK
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(
                    r.getSerialNumber() + "|" + r.getRequestDate() + "|" + r.getEmployeeCode() + "|" + r.getColUnnamed()
            ));
            return allResults;
        }

        BooleanBuilder builder = buildGuaranteeConditions(tab, startDate, endDate, status, contractStatus, enrollmentMethod, category, employeeCode);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            builder.and(employeeJInfoJ.employeeCode.in(orgEmployeeCodes));
        }

        return queryFactory.selectFrom(employeeJInfoJ)
                .where(builder)
                .fetch();
    }

    /**
     * 재정보증이력조회
     * insuranceContractStatus IS NOT NULL AND trimmed != ""
     */
    public List<EmployeeJInfoJ> searchGuaranteeHistory(
            String contractStatus, String enrollmentMethod,
            Set<String> orgEmployeeCodes) {

        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > CHUNK_SIZE) {
            List<EmployeeJInfoJ> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(orgEmployeeCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder builder = buildHistoryConditions(contractStatus, enrollmentMethod);
                builder.and(employeeJInfoJ.employeeCode.in(chunk));
                allResults.addAll(
                        queryFactory.selectFrom(employeeJInfoJ)
                                .where(builder)
                                .fetch()
                );
            }
            // dedup by composite PK
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(
                    r.getSerialNumber() + "|" + r.getRequestDate() + "|" + r.getEmployeeCode() + "|" + r.getColUnnamed()
            ));
            return allResults;
        }

        BooleanBuilder builder = buildHistoryConditions(contractStatus, enrollmentMethod);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            builder.and(employeeJInfoJ.employeeCode.in(orgEmployeeCodes));
        }

        return queryFactory.selectFrom(employeeJInfoJ)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanBuilder buildGuaranteeConditions(
            int tab,
            String startDate, String endDate,
            String status, String contractStatus,
            String enrollmentMethod, String category,
            String employeeCode) {

        BooleanBuilder builder = new BooleanBuilder();
        addGuaranteeTabFilter(builder, tab, startDate, endDate);
        builder.and(statusEq(status));
        builder.and(insuranceContractStatusEq(contractStatus));
        builder.and(enrollmentMethodEq(enrollmentMethod));
        builder.and(categoryEq(category));
        builder.and(employeeCodeEq(employeeCode));
        return builder;
    }

    private void addGuaranteeTabFilter(BooleanBuilder builder, int tab, String startDate, String endDate) {
        switch (tab) {
            case 0: // 심사신청: 신청일자 범위
                builder.and(requestDateGoe(startDate));
                builder.and(requestDateLoe(endDate));
                break;
            case 1: // 가입현황: 계약 존재하는 건만, 가입방식 A/K만
                builder.and(employeeJInfoJ.insuranceContractStatus.isNotNull());
                builder.and(employeeJInfoJ.insuranceContractStatus.ne(""));
                builder.and(employeeJInfoJ.colUnnamed.in("A", "K"));
                break;
            case 2: // 보증청구: 청구여부 Y인 건만
                builder.and(employeeJInfoJ.guaranteeInsurance_Yn.eq("Y"));
                break;
            default: // fallback: 신청일자 범위
                builder.and(requestDateGoe(startDate));
                builder.and(requestDateLoe(endDate));
                break;
        }
    }

    private BooleanBuilder buildHistoryConditions(String contractStatus, String enrollmentMethod) {
        BooleanBuilder builder = new BooleanBuilder();
        // 보험계약상태 비어있는 건 제외
        builder.and(employeeJInfoJ.insuranceContractStatus.isNotNull());
        builder.and(employeeJInfoJ.insuranceContractStatus.trim().ne(""));
        builder.and(insuranceContractStatusEq(contractStatus));
        builder.and(enrollmentMethodEq(enrollmentMethod));
        return builder;
    }

    private BooleanExpression requestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.requestDate.goe(value) : null;
    }

    private BooleanExpression requestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.requestDate.loe(value) : null;
    }

    private BooleanExpression statusEq(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.Status.eq(value) : null;
    }

    private BooleanExpression insuranceContractStatusEq(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.insuranceContractStatus.eq(value) : null;
    }

    private BooleanExpression enrollmentMethodEq(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.colUnnamed.eq(value) : null;
    }

    private BooleanExpression categoryEq(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.Category.eq(value) : null;
    }

    private BooleanExpression employeeCodeEq(String value) {
        return StringUtils.hasText(value) ? employeeJInfoJ.employeeCode.eq(value) : null;
    }
}
