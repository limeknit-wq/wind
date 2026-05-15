package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeHChJManagement.employeeHChJManagement;

@Slf4j
@Repository
public class EmployeeHChJManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeHChJManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 해촉신청 목록 검색 (보험사해촉신청)
     */
    public List<EmployeeHChJManagement> searchDismissals(
            String employeeCode,
            String processingStatus,
            String startDate,
            String endDate,
            Set<String> orgEmployeeCodes) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkProcessingStatus(processingStatus))
                .and(checkApplicationGoe(startDate))
                .and(checkApplicationLoe(endDate));

        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            if (orgEmployeeCodes.size() <= CHUNK_SIZE) {
                conditions.and(employeeHChJManagement.employeeCode.in(orgEmployeeCodes));
            } else {
                BooleanBuilder chunkBuilder = new BooleanBuilder();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                    List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                    chunkBuilder.or(employeeHChJManagement.employeeCode.in(chunk));
                }
                conditions.and(chunkBuilder);
            }
        }

        return queryFactory.selectFrom(employeeHChJManagement)
                .where(conditions)
                .fetch();
    }

    /**
     * 해촉신청 목록 검색 (페이징)
     */
    public Page<EmployeeHChJManagement> searchDismissalsPage(
            String employeeCode,
            String processingStatus,
            String startDate,
            String endDate,
            Set<String> orgEmployeeCodes,
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkProcessingStatus(processingStatus))
                .and(checkApplicationGoe(startDate))
                .and(checkApplicationLoe(endDate));

        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            if (orgEmployeeCodes.size() <= CHUNK_SIZE) {
                conditions.and(employeeHChJManagement.employeeCode.in(orgEmployeeCodes));
            } else {
                BooleanBuilder chunkBuilder = new BooleanBuilder();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                    List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                    chunkBuilder.or(employeeHChJManagement.employeeCode.in(chunk));
                }
                conditions.and(chunkBuilder);
            }
        }

        long total = queryFactory.selectFrom(employeeHChJManagement)
                .where(conditions)
                .fetchCount();

        List<EmployeeHChJManagement> content = queryFactory.selectFrom(employeeHChJManagement)
                .where(conditions)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    /**
     * 퇴사신청관리 검색 — dateField에 따라 동적 날짜 컬럼 선택
     */
    public List<EmployeeHChJManagement> searchResignations(
            String dateField,
            String startDate,
            String endDate,
            String dismissalCategory,
            String buProcessingStatus,
            String hqProcessingStatus,
            String employeeCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkCategory(dismissalCategory))
                .and(checkBuProcessingStatus(buProcessingStatus))
                .and(checkProcessingStatus(hqProcessingStatus))
                .and(checkEmployeeCode(employeeCode));

        // 동적 dateField 선택
        if (StringUtils.hasText(startDate) || StringUtils.hasText(endDate)) {
            StringPath datePath;
            if ("colUnnamed".equals(dateField)) {
                datePath = employeeHChJManagement.colUnnamed;
            } else if ("colUnnamed2".equals(dateField)) {
                datePath = employeeHChJManagement.colUnnamed2;
            } else {
                datePath = employeeHChJManagement.Application;
            }

            if (StringUtils.hasText(startDate)) {
                conditions.and(datePath.goe(startDate));
            }
            if (StringUtils.hasText(endDate)) {
                conditions.and(datePath.loe(endDate));
            }
        }

        return queryFactory.selectFrom(employeeHChJManagement)
                .where(conditions)
                .fetch();
    }

    /**
     * 일련번호로 조회
     */
    public List<EmployeeHChJManagement> findBySerialNumber(Integer serialNumber) {
        if (serialNumber == null) return Collections.emptyList();

        return queryFactory.selectFrom(employeeHChJManagement)
                .where(employeeHChJManagement.SerialNumber.eq(serialNumber))
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkProcessingStatus(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression checkBuProcessingStatus(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.businessUnitCode_ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression checkApplicationGoe(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.Application.goe(value) : null;
    }

    private BooleanExpression checkApplicationLoe(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.Application.loe(value) : null;
    }

    private BooleanExpression checkCategory(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagement.Category.eq(value) : null;
    }
}
