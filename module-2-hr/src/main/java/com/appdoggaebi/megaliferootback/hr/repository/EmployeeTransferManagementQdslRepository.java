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
        return search(employeeCode, progressStatus, startDate, endDate, null, orgEmployeeCodes, null);
    }

    /**
     * SP P_PersonnelChange_전출입승인관리_조회 대응 QueryDSL 조회
     * @param moveType          이동구분 필터 (P2→"01", P3→"02", P1→null)
     * @param orgEmployeeCodes  전출기준(B) org 필터: 사원코드 IN
     * @param orgStoreCodes     전입기준(A) org 필터: 직상점포코드_이동 IN
     */
    public List<EmployeeTransferManagement> search(
            String employeeCode,
            String progressStatus,
            String startDate,
            String endDate,
            String moveType,
            Collection<String> orgEmployeeCodes,
            Collection<String> orgStoreCodes) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkProgressStatus(progressStatus))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkMoveType(moveType))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes))
                .and(checkOrgStoreCodes(orgStoreCodes));

        return queryFactory.selectFrom(employeeTransferManagement)
                .where(conditions)
                .orderBy(employeeTransferManagement.requestDate.desc())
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

    private BooleanExpression checkMoveType(String value) {
        return StringUtils.hasText(value) ? employeeTransferManagement.moveType.eq(value) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? employeeTransferManagement.employeeCode.in(codes) : null;
    }

    /** 전입기준(A): 직상점포코드_이동 IN (org 하위 점포코드들) */
    private BooleanExpression checkOrgStoreCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? employeeTransferManagement.directStoreCodeMove.in(codes) : null;
    }
}
