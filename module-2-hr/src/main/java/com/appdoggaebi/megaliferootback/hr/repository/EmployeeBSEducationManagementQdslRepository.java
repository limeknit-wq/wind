package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBSEducationManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.List;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeBSEducationManagement.employeeBSEducationManagement;

@Slf4j
@Repository
public class EmployeeBSEducationManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeBSEducationManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 보수교육관리 검색
     */
    public List<EmployeeBSEducationManagement> searchAll(
            String employeeCode,
            String startDate,
            String endDate,
            String associationId) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkCompletionGoe(startDate))
                .and(checkCompletionLoe(endDate))
                .and(checkAssociationUniqueNumber(associationId));

        return queryFactory.selectFrom(employeeBSEducationManagement)
                .where(conditions)
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeBSEducationManagement.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkCompletionGoe(String value) {
        return StringUtils.hasText(value) ? employeeBSEducationManagement.completion.goe(value) : null;
    }

    private BooleanExpression checkCompletionLoe(String value) {
        return StringUtils.hasText(value) ? employeeBSEducationManagement.completion.loe(value) : null;
    }

    private BooleanExpression checkAssociationUniqueNumber(String value) {
        return StringUtils.hasText(value) ? employeeBSEducationManagement.associationUniqueNumber.eq(value) : null;
    }
}
