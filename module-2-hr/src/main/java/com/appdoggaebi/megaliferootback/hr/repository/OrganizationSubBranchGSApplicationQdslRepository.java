package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.OrganizationSubBranchGSApplication;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QOrganizationSubBranchGSApplication.organizationSubBranchGSApplication;

@Slf4j
@Repository
public class OrganizationSubBranchGSApplicationQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public OrganizationSubBranchGSApplicationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<OrganizationSubBranchGSApplication> searchAll(
            Set<String> headquartersCodes,
            String branchCode,
            String year,
            String month,
            String installment) {

        if (headquartersCodes != null && headquartersCodes.isEmpty()) return Collections.emptyList();

        BooleanBuilder baseConditions = new BooleanBuilder()
                .and(checkBranchCode(branchCode))
                .and(checkYear(year))
                .and(checkMonth(month))
                .and(checkInstallment(installment));

        if (headquartersCodes == null) {
            return queryFactory.selectFrom(organizationSubBranchGSApplication)
                    .where(baseConditions)
                    .fetch();
        }

        List<String> codeList = new ArrayList<>(headquartersCodes);
        List<OrganizationSubBranchGSApplication> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder conditions = new BooleanBuilder(baseConditions)
                    .and(organizationSubBranchGSApplication.headquartersCode.in(chunk));
            result.addAll(
                queryFactory.selectFrom(organizationSubBranchGSApplication)
                    .where(conditions)
                    .fetch()
            );
        }
        return result;
    }

    private BooleanExpression checkBranchCode(String value) {
        return StringUtils.hasText(value) ? organizationSubBranchGSApplication.branchCode.eq(value) : null;
    }

    private BooleanExpression checkYear(String value) {
        return StringUtils.hasText(value) ? organizationSubBranchGSApplication.applicationYear.eq(value) : null;
    }

    private BooleanExpression checkMonth(String value) {
        return StringUtils.hasText(value) ? organizationSubBranchGSApplication.application.eq(value) : null;
    }

    private BooleanExpression checkInstallment(String value) {
        return StringUtils.hasText(value) ? organizationSubBranchGSApplication.applicationInstallment.eq(value) : null;
    }
}
