package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSJInsuranceManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeSJInsuranceManagement.employeeSJInsuranceManagement;

@Slf4j
@Repository
public class EmployeeSJInsuranceManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeSJInsuranceManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeSJInsuranceManagement> searchAll(
            String employeeCode,
            String category,
            String progressStatus) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkCategory(category))
                .and(checkProgressStatus(progressStatus));

        return queryFactory.selectFrom(employeeSJInsuranceManagement)
                .where(conditions)
                .fetch();
    }

    public List<EmployeeSJInsuranceManagement> findByEmployeeCode(String employeeCode) {
        if (!StringUtils.hasText(employeeCode)) return Collections.emptyList();

        return queryFactory.selectFrom(employeeSJInsuranceManagement)
                .where(employeeSJInsuranceManagement.employeeCode.eq(employeeCode))
                .fetch();
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeSJInsuranceManagement.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkCategory(String value) {
        return StringUtils.hasText(value) ? employeeSJInsuranceManagement.Category.eq(value) : null;
    }

    private BooleanExpression checkProgressStatus(String value) {
        return StringUtils.hasText(value) ? employeeSJInsuranceManagement.progressStatus.eq(value) : null;
    }
}
