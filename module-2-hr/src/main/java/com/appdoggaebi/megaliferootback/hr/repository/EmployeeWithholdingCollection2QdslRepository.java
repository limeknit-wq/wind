package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeWithholdingCollection2;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeWithholdingCollection2.employeeWithholdingCollection2;

@Slf4j
@Repository
public class EmployeeWithholdingCollection2QdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeWithholdingCollection2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeWithholdingCollection2> findAll() {
        return queryFactory.selectFrom(employeeWithholdingCollection2)
                .fetch();
    }
}
