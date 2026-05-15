package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeCommission2ManagementMaster;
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

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeCommission2ManagementMaster.employeeCommission2ManagementMaster;

@Slf4j
@Repository
public class EmployeeCommission2ManagementMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeCommission2ManagementMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 위촉관리 마스터 검색 (페이징)
     */
    public Page<EmployeeCommission2ManagementMaster> search(
            String insuranceCompanyCode,
            String startDate,
            String endDate,
            String insurerType,
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkCommission2Goe(startDate))
                .and(checkCommission2Loe(endDate))
                .and(checkInsurerType(insurerType));

        long total = queryFactory.selectFrom(employeeCommission2ManagementMaster)
                .where(conditions)
                .fetchCount();

        List<EmployeeCommission2ManagementMaster> content = queryFactory
                .selectFrom(employeeCommission2ManagementMaster)
                .where(conditions)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    /**
     * 일련번호로 단건 조회
     */
    public List<EmployeeCommission2ManagementMaster> findBySerialNumber(Integer serialNumber) {
        if (serialNumber == null) return List.of();
        return queryFactory.selectFrom(employeeCommission2ManagementMaster)
                .where(checkSerialNumber(serialNumber))
                .fetch();
    }

    /**
     * 일련번호 IN 조회
     */
    public List<EmployeeCommission2ManagementMaster> findBySerialNumberIn(java.util.Collection<Integer> serialNumbers) {
        if (serialNumbers == null || serialNumbers.isEmpty()) return List.of();
        return queryFactory.selectFrom(employeeCommission2ManagementMaster)
                .where(checkSerialNumberIn(serialNumbers))
                .fetch();
    }

    /**
     * 위촉관리 마스터 검색 (리스트, 페이징 없이)
     */
    public List<EmployeeCommission2ManagementMaster> searchList(
            String insuranceCompanyCode,
            String startDate,
            String endDate,
            String insurerType) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkCommission2Goe(startDate))
                .and(checkCommission2Loe(endDate))
                .and(checkInsurerType(insurerType));

        return queryFactory.selectFrom(employeeCommission2ManagementMaster)
                .where(conditions)
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? employeeCommission2ManagementMaster.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkCommission2Goe(String value) {
        return StringUtils.hasText(value) ? employeeCommission2ManagementMaster.commission2.goe(value) : null;
    }

    private BooleanExpression checkCommission2Loe(String value) {
        return StringUtils.hasText(value) ? employeeCommission2ManagementMaster.commission2.loe(value) : null;
    }

    private BooleanExpression checkInsurerType(String value) {
        if (!StringUtils.hasText(value)) return null;
        if ("생보".equals(value)) {
            return employeeCommission2ManagementMaster.insuranceCompanyCode.startsWith("ISR1");
        } else if ("손보".equals(value)) {
            return employeeCommission2ManagementMaster.insuranceCompanyCode.startsWith("ISR2");
        }
        return null;
    }

    private BooleanExpression checkSerialNumber(Integer value) {
        return value != null ? employeeCommission2ManagementMaster.serialNumber.eq(value) : null;
    }

    private BooleanExpression checkSerialNumberIn(java.util.Collection<Integer> values) {
        return (values != null && !values.isEmpty()) ? employeeCommission2ManagementMaster.serialNumber.in(values) : null;
    }
}
