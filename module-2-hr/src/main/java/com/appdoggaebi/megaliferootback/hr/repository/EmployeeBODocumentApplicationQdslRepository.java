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

    public List<EmployeeBODocumentApplication> search(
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
        builder.and(checkRequestDateGoe(startDate));
        builder.and(checkRequestDateLoe(endDate));
        builder.and(checkProcessingStatus(status));
        builder.and(checkApplicationEmployeeCode(employeeCode));
        return builder;
    }

    private BooleanExpression checkRequestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.requestDate.goe(value) : null;
    }

    private BooleanExpression checkRequestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.requestDate.loe(value) : null;
    }

    private BooleanExpression checkProcessingStatus(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression checkApplicationEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeBODocumentApplication.applicationEmployeeCode.eq(value) : null;
    }
}
