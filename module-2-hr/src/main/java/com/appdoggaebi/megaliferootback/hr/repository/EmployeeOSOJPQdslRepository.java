package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOSOJP;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeOSOJP.employeeOSOJP;

@Slf4j
@Repository
public class EmployeeOSOJPQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeOSOJPQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeOSOJP> search(
            String insuranceCompanyCode,
            String startDate,
            String endDate) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkCategoryTransfer())
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate));

        return queryFactory.selectFrom(employeeOSOJP)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkCategoryTransfer() {
        return employeeOSOJP.Category.eq("C");
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? employeeOSOJP.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkStartDate(String value) {
        return StringUtils.hasText(value) ? employeeOSOJP.colUnnamed.goe(value) : null;
    }

    private BooleanExpression checkEndDate(String value) {
        return StringUtils.hasText(value) ? employeeOSOJP.colUnnamed.loe(value) : null;
    }
}
