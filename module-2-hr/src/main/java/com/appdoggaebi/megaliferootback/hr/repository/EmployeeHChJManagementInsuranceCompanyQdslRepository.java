package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagementInsuranceCompany;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeHChJManagementInsuranceCompany.employeeHChJManagementInsuranceCompany;

@Slf4j
@Repository
public class EmployeeHChJManagementInsuranceCompanyQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeHChJManagementInsuranceCompanyQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeHChJManagementInsuranceCompany> search(
            String startDate, String endDate,
            String registrationCategory, String insuranceCompanyCode,
            String buStatus, String hqStatus, String employeeCode) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(checkRequestDateGoe(startDate));
        builder.and(checkRequestDateLoe(endDate));
        builder.and(checkRegistrationCategory(registrationCategory));
        builder.and(checkInsuranceCompanyCode(insuranceCompanyCode));
        builder.and(checkBuStatus(buStatus));
        builder.and(checkHqStatus(hqStatus));
        builder.and(checkEmployeeCode(employeeCode));

        return queryFactory.selectFrom(employeeHChJManagementInsuranceCompany)
                .where(builder)
                .fetch();
    }

    public List<EmployeeHChJManagementInsuranceCompany> findBySerialNumberIn(Collection<Integer> serialNumbers) {
        if (serialNumbers == null || serialNumbers.isEmpty()) {
            return Collections.emptyList();
        }
        List<Integer> list = new ArrayList<>(serialNumbers);
        List<EmployeeHChJManagementInsuranceCompany> result = new ArrayList<>();
        for (int i = 0; i < list.size(); i += CHUNK_SIZE) {
            List<Integer> chunk = list.subList(i, Math.min(i + CHUNK_SIZE, list.size()));
            result.addAll(
                    queryFactory.selectFrom(employeeHChJManagementInsuranceCompany)
                            .where(employeeHChJManagementInsuranceCompany.InsuranceCompanyProcessing_SerialNumber.in(chunk))
                            .fetch()
            );
        }
        return result;
    }

    public List<EmployeeHChJManagementInsuranceCompany> findByEmployeeCode(String employeeCode) {
        if (!StringUtils.hasText(employeeCode)) {
            return Collections.emptyList();
        }
        return queryFactory.selectFrom(employeeHChJManagementInsuranceCompany)
                .where(checkEmployeeCode(employeeCode))
                .fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkRequestDateGoe(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.requestDate.goe(value) : null;
    }

    private BooleanExpression checkRequestDateLoe(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.requestDate.loe(value) : null;
    }

    private BooleanExpression checkRegistrationCategory(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.registrationCategory.eq(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.InsuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkBuStatus(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.businessUnitCode_ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression checkHqStatus(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.ProcessingStatus.eq(value) : null;
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeHChJManagementInsuranceCompany.EmployeeCode.eq(value) : null;
    }
}
