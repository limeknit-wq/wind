package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagementDetail;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeHChJManagementDetail.employeeHChJManagementDetail;

@Slf4j
@Repository
public class EmployeeHChJManagementDetailQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeHChJManagementDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeHChJManagementDetail> findBySerialNumber(Integer serialNumber) {
        if (serialNumber == null) return Collections.emptyList();

        return queryFactory.selectFrom(employeeHChJManagementDetail)
                .where(checkSerialNumber(serialNumber))
                .fetch();
    }

    // --- private helpers ---

    private BooleanExpression checkSerialNumber(Integer value) {
        return value != null ? employeeHChJManagementDetail.serialNumber.eq(value) : null;
    }
}
