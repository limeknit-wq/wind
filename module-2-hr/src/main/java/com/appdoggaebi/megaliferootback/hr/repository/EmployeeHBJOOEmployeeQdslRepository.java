package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHBJOOEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeHBJOOEmployee.employeeHBJOOEmployee;

@Slf4j
@Repository
public class EmployeeHBJOOEmployeeQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeHBJOOEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 후보자 영업사원 검색 (페이징)
     */
    public Page<EmployeeHBJOOEmployee> search(
            String startDate,
            String endDate,
            Set<String> directStoreCodes,
            String buProgressStatus,
            String hqProgressStatus,
            String employeeCode,
            String employeeName,
            String excludeHqApproval,
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkRequestDateGoe(startDate))
                .and(checkRequestDateLoe(endDate))
                .and(buProgressStatusEq(buProgressStatus))
                .and(hqProgressStatusEq(hqProgressStatus))
                .and(employeeCodeEq(employeeCode))
                .and(employeeNameContains(employeeName))
                .and(excludeHqApproval(excludeHqApproval));

        if (directStoreCodes != null && !directStoreCodes.isEmpty()) {
            conditions.and(checkDirectStoreIn(directStoreCodes));
        }

        long total = queryFactory.selectFrom(employeeHBJOOEmployee)
                .where(conditions)
                .fetchCount();

        List<EmployeeHBJOOEmployee> content = queryFactory.selectFrom(employeeHBJOOEmployee)
                .where(conditions)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    /**
     * 위촉신청자 심사현황 카운트: 신청 / 사업단승인 / 본사승인
     */
    public Map<String, Long> countByStatus(
            String startDate, String endDate, Set<String> directStoreCodes) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkRequestDateGoe(startDate))
                .and(checkRequestDateLoe(endDate));

        if (directStoreCodes != null && !directStoreCodes.isEmpty()) {
            base.and(checkDirectStoreIn(directStoreCodes));
        }

        // 신청: 사업단_진행상태 = '신청'
        long applied = queryFactory.selectFrom(employeeHBJOOEmployee)
                .where(base, employeeHBJOOEmployee.businessUnitCode_ProgressStatus.eq("신청"))
                .fetchCount();

        // 사업단승인: 사업단_진행상태 = '사업단승인'
        long buApproved = queryFactory.selectFrom(employeeHBJOOEmployee)
                .where(base, employeeHBJOOEmployee.businessUnitCode_ProgressStatus.eq("사업단승인"))
                .fetchCount();

        // 본사승인: 본사_진행상태 = '본사승인'
        long hqApproved = queryFactory.selectFrom(employeeHBJOOEmployee)
                .where(base, employeeHBJOOEmployee.ProgressStatus.eq("본사승인"))
                .fetchCount();

        Map<String, Long> result = new LinkedHashMap<>();
        result.put("applied", applied);
        result.put("buApproved", buApproved);
        result.put("hqApproved", hqApproved);
        return result;
    }

    // --- private helpers ---

    private BooleanExpression checkRequestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.requestDate.goe(value) : null;
    }

    private BooleanExpression checkRequestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.requestDate.loe(value) : null;
    }

    private BooleanExpression checkDirectStoreIn(Set<String> values) {
        return (values != null && !values.isEmpty()) ? employeeHBJOOEmployee.directStore.in(values) : null;
    }

    private BooleanExpression buProgressStatusEq(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.businessUnitCode_ProgressStatus.eq(value) : null;
    }

    private BooleanExpression hqProgressStatusEq(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.ProgressStatus.eq(value) : null;
    }

    private BooleanExpression employeeCodeEq(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.employeeCode.eq(value) : null;
    }

    private BooleanExpression employeeNameContains(String value) {
        return StringUtils.hasText(value) ? employeeHBJOOEmployee.Name.contains(value) : null;
    }

    /** 본사승인제외: "Y"일 때 본사_진행상태 != '본사승인' */
    private BooleanExpression excludeHqApproval(String value) {
        return "Y".equals(value) ? employeeHBJOOEmployee.ProgressStatus.ne("본사승인") : null;
    }
}
