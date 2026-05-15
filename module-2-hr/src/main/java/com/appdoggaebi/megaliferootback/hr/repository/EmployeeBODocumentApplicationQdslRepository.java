package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBODocumentApplication;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeBODocumentApplication.employeeBODocumentApplication;

@Slf4j
@Repository
public class EmployeeBODocumentApplicationQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeBODocumentApplicationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeBODocumentApplication> searchAll(
            String startDate, String endDate,
            String status, String employeeCode,
            Set<String> orgEmployeeCodes) {

        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > CHUNK_SIZE) {
            List<EmployeeBODocumentApplication> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(orgEmployeeCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder builder = buildConditions(startDate, endDate, status, employeeCode);
                builder.and(employeeBODocumentApplication.applicationEmployeeCode.in(chunk));
                allResults.addAll(
                        queryFactory.selectFrom(employeeBODocumentApplication)
                                .where(builder)
                                .fetch()
                );
            }
            // dedup by composite PK (serialNumber + applicationEmployeeCode)
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber() + "|" + r.getApplicationEmployeeCode()));
            return allResults;
        }

        BooleanBuilder builder = buildConditions(startDate, endDate, status, employeeCode);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            builder.and(employeeBODocumentApplication.applicationEmployeeCode.in(orgEmployeeCodes));
        }

        return queryFactory.selectFrom(employeeBODocumentApplication)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanBuilder buildConditions(
            String startDate, String endDate,
            String status, String employeeCode) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(requestDateGoe(startDate));
        builder.and(requestDateLoe(endDate));
        builder.and(processingStatusEq(status));
        builder.and(applicationEmployeeCodeEq(employeeCode));
        return builder;
    }

    private BooleanExpression requestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.requestDate.goe(value) : null;
    }

    private BooleanExpression requestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.requestDate.loe(value) : null;
    }

    private BooleanExpression processingStatusEq(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression applicationEmployeeCodeEq(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.applicationEmployeeCode.eq(value) : null;
    }
}
