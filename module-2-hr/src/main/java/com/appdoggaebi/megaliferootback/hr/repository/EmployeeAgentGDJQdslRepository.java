package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeAgentGDJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeAgentGDJ.employeeAgentGDJ;

@Slf4j
@Repository
public class EmployeeAgentGDJQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeAgentGDJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeAgentGDJ> search(
            String registrationCategory, String employeeCode,
            String processingStatus,
            String startDate, String endDate,
            Set<String> orgEmployeeCodes) {

        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > CHUNK_SIZE) {
            List<EmployeeAgentGDJ> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(orgEmployeeCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder builder = buildConditions(registrationCategory, employeeCode, processingStatus, startDate, endDate);
                builder.and(employeeAgentGDJ.employeeCode.in(chunk));
                allResults.addAll(
                        queryFactory.selectFrom(employeeAgentGDJ)
                                .where(builder)
                                .fetch()
                );
            }
            // dedup by serialNumber (single PK)
            Set<Long> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber()));
            return allResults;
        }

        BooleanBuilder builder = buildConditions(registrationCategory, employeeCode, processingStatus, startDate, endDate);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            builder.and(checkEmployeeCodeIn(orgEmployeeCodes));
        }

        return queryFactory.selectFrom(employeeAgentGDJ)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanBuilder buildConditions(
            String registrationCategory, String employeeCode,
            String processingStatus,
            String startDate, String endDate) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(checkRegistrationCategory(registrationCategory));
        builder.and(checkEmployeeCode(employeeCode));
        builder.and(checkProcessingStatus(processingStatus));
        builder.and(checkDateValueGoe(startDate));
        builder.and(checkDateValueLoe(endDate));
        return builder;
    }

    private BooleanExpression checkRegistrationCategory(String value) {
        return StringUtils.hasText(value) ? employeeAgentGDJ.registrationCategory.eq(value) : null;
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeAgentGDJ.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkProcessingStatus(String value) {
        return StringUtils.hasText(value) ? employeeAgentGDJ.processingStatus.eq(value) : null;
    }

    private BooleanExpression checkDateValueGoe(String value) {
        return StringUtils.hasText(value) ? employeeAgentGDJ.DateValue.goe(value) : null;
    }

    private BooleanExpression checkDateValueLoe(String value) {
        return StringUtils.hasText(value) ? employeeAgentGDJ.DateValue.loe(value) : null;
    }

    private BooleanExpression checkEmployeeCodeIn(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? employeeAgentGDJ.employeeCode.in(codes) : null;
    }
}
