package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeJNameSIssueApplication;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeJNameSIssueApplication.employeeJNameSIssueApplication;

@Slf4j
@Repository
public class EmployeeJNameSIssueApplicationQdslRepository {

    // OR절(issue IN + application IN)이 파라미터를 2배로 사용하므로 1000 청크 (1000*2=2000 < MSSQL 2100 제한)
    private static final int CHUNK_SIZE = 1000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeJNameSIssueApplicationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeJNameSIssueApplication> search(
            Set<String> orgEmployeeCodes,
            String startDate, String endDate,
            String certificateType, String status,
            String publishedYn, String issueEmployeeCode,
            String issueEmployeeName) {

        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > CHUNK_SIZE) {
            // chunk-aware: OR doubles params so 1000 per chunk
            List<EmployeeJNameSIssueApplication> allResults = new ArrayList<>();
            List<String> codeList = new ArrayList<>(orgEmployeeCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder builder = buildCommonConditions(startDate, endDate, certificateType, status, publishedYn, issueEmployeeCode, issueEmployeeName);
                builder.and(
                        employeeJNameSIssueApplication.issue.in(chunk)
                                .or(employeeJNameSIssueApplication.application.in(chunk))
                );
                allResults.addAll(
                        queryFactory.selectFrom(employeeJNameSIssueApplication)
                                .where(builder)
                                .fetch()
                );
            }
            // deduplicate by composite key
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(
                    r.getSerialNumber() + "|" + r.getNameKind() + "|" + r.getDocument2Number() + "|" + r.getRequestDate()
            ));
            return allResults;
        }

        BooleanBuilder builder = buildCommonConditions(startDate, endDate, certificateType, status, publishedYn, issueEmployeeCode, issueEmployeeName);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            builder.and(checkIssueOrApplicationIn(orgEmployeeCodes));
        }

        return queryFactory.selectFrom(employeeJNameSIssueApplication)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanBuilder buildCommonConditions(
            String startDate, String endDate,
            String certificateType, String status,
            String publishedYn, String issueEmployeeCode,
            String issueEmployeeName) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(checkNotDeleted());
        builder.and(checkRequestDateGoe(startDate));
        builder.and(checkRequestDateLoe(endDate));
        builder.and(checkNameKind(certificateType));
        builder.and(checkApplicationStatus(status));
        builder.and(checkPublishedYn(publishedYn));
        builder.and(checkIssue(issueEmployeeCode));
        builder.and(checkIssueNameContains(issueEmployeeName));
        return builder;
    }

    /** deletedYn != 'T' OR deletedYn IS NULL */
    private BooleanExpression checkNotDeleted() {
        return employeeJNameSIssueApplication.deletedYn.ne("T")
                .or(employeeJNameSIssueApplication.deletedYn.isNull());
    }

    private BooleanExpression checkIssueOrApplicationIn(Collection<String> codes) {
        return employeeJNameSIssueApplication.issue.in(codes)
                .or(employeeJNameSIssueApplication.application.in(codes));
    }

    private BooleanExpression checkRequestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.requestDate.goe(value) : null;
    }

    private BooleanExpression checkRequestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.requestDate.loe(value) : null;
    }

    private BooleanExpression checkNameKind(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.NameKind.eq(value) : null;
    }

    private BooleanExpression checkApplicationStatus(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.applicationStatus.eq(value) : null;
    }

    private BooleanExpression checkPublishedYn(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.Yn.eq(value) : null;
    }

    private BooleanExpression checkIssue(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.issue.eq(value) : null;
    }

    private BooleanExpression checkIssueNameContains(String value) {
        return StringUtils.hasText(value) ? employeeJNameSIssueApplication.issueName.contains(value) : null;
    }
}
