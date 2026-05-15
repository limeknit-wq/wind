package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeInsuranceCompanySSODDetail;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeInsuranceCompanySSODDetail.employeeInsuranceCompanySSODDetail;

@Slf4j
@Repository
public class EmployeeInsuranceCompanySSODDetailQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeInsuranceCompanySSODDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeInsuranceCompanySSODDetail> findByApplicationSerialNumber(Integer serialNumber) {
        if (serialNumber == null) return Collections.emptyList();

        return queryFactory.selectFrom(employeeInsuranceCompanySSODDetail)
                .where(checkApplicationSerialNumber(serialNumber))
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkApplicationSerialNumber(Integer value) {
        return value != null ? employeeInsuranceCompanySSODDetail.applicationSerialNumber.eq(value) : null;
    }
}
