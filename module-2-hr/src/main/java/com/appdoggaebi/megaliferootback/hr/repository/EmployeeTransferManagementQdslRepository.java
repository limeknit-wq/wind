package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeTransferManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeTransferManagement.employeeTransferManagement;

@Slf4j
@Repository
public class EmployeeTransferManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeTransferManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeTransferManagement> search(
            String employeeCode,
            String progressStatus,
            String startDate,
            String endDate) {
        return search(employeeCode, progressStatus, startDate, endDate, null);
    }

    public List<EmployeeTransferManagement> search(
            String employeeCode,
            String progressStatus,
            String startDate,
            String endDate,
            Collection<String> orgEmployeeCodes) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkProgressStatus(progressStatus))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));

        return queryFactory.selectFrom(employeeTransferManagement)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeTransferManagement.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkProgressStatus(String value) {
        return StringUtils.hasText(value) ? employeeTransferManagement.progressStatus.eq(value) : null;
    }

    private BooleanExpression checkStartDate(String value) {
        return StringUtils.hasText(value) ? employeeTransferManagement.requestDate.goe(value) : null;
    }

    private BooleanExpression checkEndDate(String value) {
        return StringUtils.hasText(value) ? employeeTransferManagement.requestDate.loe(value) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? employeeTransferManagement.registerEmployeeCode.in(codes) : null;
    }
}
