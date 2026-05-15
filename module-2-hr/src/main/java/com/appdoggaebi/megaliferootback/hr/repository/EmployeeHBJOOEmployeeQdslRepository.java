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

import java.util.List;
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
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkRequestDateGoe(startDate))
                .and(checkRequestDateLoe(endDate));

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
}
